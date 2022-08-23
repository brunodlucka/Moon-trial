import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const TITLE = 'Montreal Viagens';

const toastErro = (message, eventDispatcher, error) => {
    const event = new ShowToastEvent({
        title: TITLE,
        message: message,
        variant: 'error',
        mode: 'dismissable',
    });
    eventDispatcher.dispatchEvent(event);
    if (error && error.body && error.body.message) {
        console.error(error.body.message);
    }
};

const toastSucesso = (message, eventDispatcher) => {
    const event = new ShowToastEvent({
        title: TITLE,
        message: message,
        variant: 'success',
        mode: 'dismissable',
    });
    eventDispatcher.dispatchEvent(event);
};

const toastAviso = (message, eventDispatcher) => {
    const event = new ShowToastEvent({
        title: TITLE,
        message: message,
        variant: 'warning',
        mode: 'dismissable',
    });
    eventDispatcher.dispatchEvent(event);
};

export { toastAviso, toastSucesso, toastErro }