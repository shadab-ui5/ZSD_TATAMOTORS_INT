@EndUserText.label: 'Billing Doc API (custom entity)'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_BILLINGDOC_QUERY'
define custom entity ZI_BILLINGDOC_API

{

  key BillingDocument   : abap.char(10); 
      POReference       : abap.char(40);
      SlNo              : abap.numc(2);
      Quantity          : abap.dec(15,3);
      InvNo             : abap.char(10);
      InvDate           : abap.dats;
      UnitPrice         : abap.dec(15,2);
      NetUnitPrice      : abap.dec(15,2);
      TotalAmount       : abap.dec(15,2);
      AssessibleValue   : abap.dec(15,2);
      SGSTValue         : abap.dec(15,2);
      CGSTValue         : abap.dec(15,2);
      IGSTValue         : abap.dec(15,2);
      SGSTRate          : abap.dec(5,2);
      CGSTRate          : abap.dec(5,2);
      IGSTRate          : abap.dec(5,2);
      TotalInvoiceValue : abap.dec(15,2);
      Currency          : abap.char(3);
      SupplierGSTIN     : abap.char(20);
      VehicleNumber     : abap.char(20);
      PartRevision      : abap.char(10);
      BuyerGSTIN        : abap.char(20);
      IRNNumber         : abap.char(64);
      Status            : abap.char(1);
}
