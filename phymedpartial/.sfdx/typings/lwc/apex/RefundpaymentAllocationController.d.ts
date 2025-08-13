declare module "@salesforce/apex/RefundpaymentAllocationController.getRecordDetails" {
  export default function getRecordDetails(param: {paymentId: any}): Promise<any>;
}
declare module "@salesforce/apex/RefundpaymentAllocationController.createAppliedPayment" {
  export default function createAppliedPayment(param: {listofRecords: any, paymentId: any, categoryType: any, glaccount: any, additionalAmount: any}): Promise<any>;
}
declare module "@salesforce/apex/RefundpaymentAllocationController.updateClaimlines" {
  export default function updateClaimlines(param: {lstSelectedClaimLines: any, updatePaymentList: any}): Promise<any>;
}
declare module "@salesforce/apex/RefundpaymentAllocationController.setObjectToRecentItems" {
  export default function setObjectToRecentItems(param: {recordId: any}): Promise<any>;
}
