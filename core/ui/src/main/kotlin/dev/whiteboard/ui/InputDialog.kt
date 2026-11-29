package dev.whiteboard.ui

import android.os.Build
import android.view.View
import android.view.ViewTreeObserver
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.material3.AlertDialog
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.view.SoftwareKeyboardControllerCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

private class DialogInputCloser {
    var close: () -> Unit = {}
}

/** Release the focused owner before opening a modal, then own its eventual IME return. */
@Suppress("DEPRECATION") // The owner can be another Dialog; its View identifies the correct controller.
private class OwnerInputReturn(private val view: View, private val closeInput: () -> Unit, private val hideReturnedInput: () -> Unit) :
    ViewTreeObserver.OnWindowFocusChangeListener,
    View.OnAttachStateChangeListener,
    WindowInsetsControllerCompat.OnControllableInsetsChangedListener {
    private var observer: ViewTreeObserver? = null
    private var controller: WindowInsetsControllerCompat? = null
    var ready by mutableStateOf(false)
        private set
    private var preparing = false
    private var inputReleased = false
    private var closeRequested = false
    private var returned = false
    private var controlReceived = false
    private val preparedFrame = Runnable {
        if (preparing && view.isAttachedToWindow) completePreparation()
    }
    private val finish = Runnable {
        if (!view.isAttachedToWindow || !view.hasWindowFocus() || view.rootView.findFocus()?.onCheckIsTextEditor() == true) {
            detach()
        } else {
            // Do not clear fresh focus or enqueue another Compose input command here.
            hideReturnedInput()
            if (Build.VERSION.SDK_INT >= 30 && !controlReceived) {
                if (controller == null) {
                    controller = ViewCompat.getWindowInsetsController(view)
                    controller?.addOnControllableInsetsChangedListener(this) ?: detach()
                }
            } else {
                detach()
            }
        }
    }

    fun prepare() {
        preparing = true
        observe()
        prepareAttachedOwner()
    }

    private fun completePreparation() {
        preparing = false
        detach()
        ready = true
    }

    private fun prepareAttachedOwner() {
        if (!preparing || !view.isAttachedToWindow || inputReleased) return
        if (!view.hasWindowFocus()) {
            // A sibling modal can own input while its composition owner is the Activity.
            // Leave that background owner's session alone; waiting for it would block
            // the new dialog until the sibling closes.
            completePreparation()
            return
        }
        inputReleased = true
        closeInput()
        if (preparing && view.isAttachedToWindow) {
            // Compose processes legacy input commands on the platform frame callback.
            // Complete that frame even if another window takes focus in the meantime.
            view.postOnAnimation(preparedFrame)
        }
    }

    fun cancelPreparation() {
        if (!preparing) return
        preparing = false
        detach()
    }

    fun close() {
        // Actions and disposal both request return cleanup. Subscribe once so a
        // successor's focus transition cannot schedule duplicate hides.
        if (closeRequested) return
        closeRequested = true
        // Preparation cleared input only if the owner held window focus.
        // A background StopInput can restart that old editor after its successor.
        if (!view.isAttachedToWindow || view.hasWindowFocus()) return
        returned = false
        controlReceived = false
        observe()
    }

    private fun observe() {
        observer?.takeIf { it.isAlive }?.removeOnWindowFocusChangeListener(this)
        // A floating observer can migrate its listeners when the View attaches.
        view.viewTreeObserver.removeOnWindowFocusChangeListener(this)
        observer = view.viewTreeObserver.also { it.addOnWindowFocusChangeListener(this) }
        view.removeOnAttachStateChangeListener(this)
        view.addOnAttachStateChangeListener(this)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        if (preparing) {
            prepareAttachedOwner()
            return
        }
        if (!closeRequested) return
        if (!hasFocus) {
            if (returned) detach()
            return
        }
        returned = true
        // The platform restores its focused editor during window focus dispatch. Release
        // it after that dispatch, rather than clearing only the outgoing dialog's state.
        view.postOnAnimation(finish)
    }

    override fun onControllableInsetsChanged(controller: WindowInsetsControllerCompat, typeMask: Int) {
        if (controlReceived || this.controller == null || (typeMask and WindowInsetsCompat.Type.ime()) == 0) return
        controlReceived = true
        // Run after this control transaction is applied. API 30 can otherwise restore
        // an old requested-visible state after the preceding window-focus hide.
        // Remove the listener in finish/detach too: API 30 iterates a fixed list size
        // here, so removing it during dispatch can crash InsetsController itself.
        view.post(finish)
    }

    private fun clearController() {
        val previous = controller
        controller = null
        previous?.removeOnControllableInsetsChangedListener(this)
    }

    private fun detach() {
        observer?.takeIf { it.isAlive }?.removeOnWindowFocusChangeListener(this)
        observer = null
        clearController()
        view.removeOnAttachStateChangeListener(this)
        view.removeCallbacks(finish)
        view.removeCallbacks(preparedFrame)
    }

    override fun onViewAttachedToWindow(view: View) {
        if (preparing) {
            observe()
            prepareAttachedOwner()
        }
    }
    override fun onViewDetachedFromWindow(view: View) {
        if (preparing) {
            observer?.takeIf { it.isAlive }?.removeOnWindowFocusChangeListener(this)
            observer = null
            inputReleased = false
            view.removeCallbacks(preparedFrame)
        } else {
            detach()
        }
    }
}

@Composable
private fun rememberOwnerInputCloser(): OwnerInputReturn {
    val view = LocalView.current
    val currentClose by rememberUpdatedState(rememberInputCloser())
    val keyboard = remember(view) { SoftwareKeyboardControllerCompat(view) }
    val relay = remember(view, keyboard) { OwnerInputReturn(view, { currentClose() }, keyboard::hide) }
    DisposableEffect(relay) {
        relay.prepare()
        onDispose { relay.cancelPreparation() }
    }
    return relay
}

/** Call from the window that owns the input, including an AlertDialog content/button slot. */
@Composable
fun rememberInputCloser(): () -> Unit {
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val view = LocalView.current
    val platformKeyboard = remember(view) { SoftwareKeyboardControllerCompat(view) }
    return remember(focus, keyboard, platformKeyboard) {
        {
            focus.clearFocus(force = true)
            keyboard?.hide()
            // Android 11+ owns IME visibility through this window's insets controller;
            // AndroidX also handles legacy windows and unavailable insets control.
            platformKeyboard.hide()
        }
    }
}

/** Close this dialog's input; its prepared owner handles the eventual focus return. */
@Composable
private fun rememberDialogInputCloser(ownerClose: () -> Unit): () -> Unit {
    val dialogClose = rememberInputCloser()
    return remember(dialogClose, ownerClose) {
        {
            dialogClose()
            ownerClose()
        }
    }
}

/** Clears the dialog's own input session before its window is removed. */
@Composable
fun InputDialog(dismiss: () -> Unit, content: @Composable (closeKeyboard: () -> Unit) -> Unit) {
    val input = remember { DialogInputCloser() }
    val owner = rememberOwnerInputCloser()
    if (!owner.ready) return
    val ownerClose = remember(owner) { owner::close }
    Dialog(
        onDismissRequest = {
            input.close()
            dismiss()
        },
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)
    ) {
        MatchWindowSystemBars()
        val closeKeyboard = rememberDialogInputCloser(ownerClose)
        SideEffect { input.close = closeKeyboard }
        DisposableEffect(input, ownerClose) {
            onDispose {
                ownerClose()
                input.close = {}
            }
        }
        content(closeKeyboard)
    }
}

/** Material input alert that keeps its surface above system bars and the keyboard. */
@Composable
fun InputAlertDialog(
    onDismissRequest: () -> Unit,
    title: @Composable () -> Unit,
    text: @Composable (closeKeyboard: () -> Unit) -> Unit,
    confirmButton: @Composable (closeKeyboard: () -> Unit) -> Unit,
    dismissButton: @Composable (closeKeyboard: () -> Unit) -> Unit,
    modifier: Modifier = Modifier,
    properties: DialogProperties = DialogProperties(decorFitsSystemWindows = false)
) {
    val input = remember { DialogInputCloser() }
    val owner = rememberOwnerInputCloser()
    if (!owner.ready) return
    val ownerClose = remember(owner) { owner::close }
    AlertDialog(
        onDismissRequest = {
            input.close()
            onDismissRequest()
        },
        modifier = modifier.systemBarsPadding().imePadding(),
        properties = properties,
        title = title,
        text = {
            MatchWindowSystemBars()
            val closeKeyboard = rememberDialogInputCloser(ownerClose)
            SideEffect { input.close = closeKeyboard }
            DisposableEffect(input, ownerClose) {
                onDispose {
                    ownerClose()
                    input.close = {}
                }
            }
            text(closeKeyboard)
        },
        confirmButton = { confirmButton(rememberDialogInputCloser(ownerClose)) },
        dismissButton = { dismissButton(rememberDialogInputCloser(ownerClose)) }
    )
}
