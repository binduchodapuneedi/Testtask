import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import createPaymentrecord from '@salesforce/apex/Paymentvoidcontroller.createPaymentrecord';
export default class Voidinitialpaymentscreen extends  NavigationMixin (LightningElement) {
 @api recordId; // Current Payment__c record ID
    voidreason = '';
    voidamount;

    handleNoteChange(event) {
        this.voidreason = event.target.value;
    }

    handleAmountChange(event) {
        this.voidamount = event.target.value;
    }
    handlecancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleSave() {
        // Validate inputs
        const isValid = [...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, input) => {
                input.reportValidity();
                return validSoFar && input.checkValidity();
            }, true);

        if (!isValid) {
            return;
        }

        // Call Apex to create record
        createPaymentrecord({
            parentPaymentId: this.recordId,
            voidreason: this.voidreason,
            voidamount: this.voidamount
        })
        .then(newPaymentId => {
            // Show toast
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Payment created successfully',
                variant: 'success'
            }));

            // ✅ Navigate to newly created record
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: newPaymentId,
                    objectApiName: 'Payment__c',
                    actionName: 'view'
                }
            });
        })
        .catch(error => {
            let errorMsg = 'Unknown error';
            if (error && error.body && error.body.message) {
                errorMsg = error.body.message;
            } else if (error && error.message) {
                errorMsg = error.message;
            }

            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: errorMsg,
                variant: 'error'
            }));
        });
    }
}