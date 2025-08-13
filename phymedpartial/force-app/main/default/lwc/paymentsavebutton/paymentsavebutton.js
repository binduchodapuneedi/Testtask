import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
export default class PaymentsavelButton extends NavigationMixin(LightningElement) {
     @api recordId; 
     handleSave() {
        console.log('recordId received:', this.recordId);
        window.top.location.href = `/lightning/r/Payment__c/${this.recordId}/view`;
      // if (this.recordId) {
       // window.top.location.assign(`/lightning/r/ClinicalEncounter/${this.recordId}/view`);
    //} else {
       // console.error('No recordId provided');
   // }
     }
     }