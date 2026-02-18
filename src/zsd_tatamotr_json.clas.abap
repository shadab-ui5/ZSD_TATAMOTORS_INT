CLASS zsd_tatamotr_json DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES  if_oo_adt_classrun.

    CLASS-DATA : distan TYPE string.

    CLASS-METHODS :
      get_json_data
        IMPORTING documentno    TYPE string
                  file          TYPE string OPTIONAL
        RETURNING VALUE(result) TYPE string  .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_TATAMOTR_JSON IMPLEMENTATION.


  METHOD get_json_data.

    DATA date TYPE string.

    DATA : unitprice    TYPE p DECIMALS 2,
           netunitprice TYPE p DECIMALS 2,
           totamt       TYPE p DECIMALS 2,
           assamt       TYPE p DECIMALS 2,
           sgstval      TYPE string,
           cgstval      TYPE string,
           igstval      TYPE string,
           sgstrt       TYPE string,
           cgstrt       TYPE string,
           igstrt       TYPE string,
           totitemval   TYPE p DECIMALS 2,
           qty          TYPE p DECIMALS 0.

    SELECT * FROM zsd_invoiceno_api2
            WHERE invoiceno = @documentno
            INTO TABLE @DATA(tata_motrs).

    SORT tata_motrs ASCENDING BY invoiceno .
    READ TABLE tata_motrs INTO DATA(wa_tata) INDEX 1 .

    date = wa_tata-billingdocumentdate+6(2) && '.' &&
           wa_tata-billingdocumentdate+4(2) && '.' &&
           wa_tata-billingdocumentdate+0(4).

    unitprice = wa_tata-unitprice.
    netunitprice = wa_tata-netunitprice.
    totamt = wa_tata-totalnetamount.
    assamt = wa_tata-assessiblevalue.

    IF wa_tata-sgst <> '0.00'.
      sgstval = round( val = wa_tata-sgst dec = 2 ).
    ENDIF.

    IF wa_tata-cgst <> '0.00'.
      cgstval = round( val = wa_tata-cgst dec = 2 ).
    ENDIF.

    IF wa_tata-igst <> '0.00'.
      igstval = round( val = wa_tata-igst dec = 2 ).
    ENDIF.

    IF wa_tata-sgstrate <> '0.00'.
      sgstrt = round( val = wa_tata-sgstrate dec = 2 ).
    ENDIF.

    IF wa_tata-cgstrate <> '0.00'.
      cgstrt = round( val = wa_tata-cgstrate dec = 2 ).
    ENDIF.

    IF wa_tata-igstrate <> '0.00'.
      igstrt = round( val = wa_tata-igstrate dec = 2 ).
    ENDIF.

    totitemval = wa_tata-totalnetamount + wa_tata-sgst + wa_tata-cgst + wa_tata-igst.
    qty = wa_tata-billingquantity.


    IF sy-subrc = 0.
      DATA bracketo TYPE string VALUE '{' .
      DATA bracketc TYPE string VALUE '}' .
      DATA(ls_json) =
                       |{ bracketo }"PORefr":"{ wa_tata-po_reference }",| &&
                       |"SlNo":"{ '10' }",| && "wa_tata-srno
                       |"Qty":"{ qty }",| &&
                       |"Inv_No":"{ wa_tata-invoiceno }",| &&
                       |"Inv_Dt":"{ date }",| &&
                       |"UnitPrice":"{ unitprice }",| &&
                       |"NetUnitPrice":"{ netunitprice }",| &&
                       |"TotAmt":"{ totamt }",| &&
                       |"AssAmt":"{ assamt }",| &&
                       |"SgstVal":"{ sgstval }",| &&
                       |"CgstVal":"{ cgstval }",| &&
                       |"IgstVal":"{ igstval }",| &&
                       |"SGstRt":"{ sgstrt }",| &&
                       |"CGstRt":"{ cgstrt }",| &&
                       |"IGstRt":"{ igstrt }",| &&
                       |"TotItemVal":"{ totitemval }",| &&
                       |"ForCur":"{ wa_tata-currency }",| &&
                       |"Sup_Gstin":"{ wa_tata-supplier_gstno }",| &&
                       |"VehNo":"{ wa_tata-yy1_vehiclenumber_bdh }",| &&
                       |"Part_Rev":"{ wa_tata-partrevision }",| &&
                       |"Buy_Gstin":"{ wa_tata-buyergstin }",| &&
                       |"Irn":"{ wa_tata-irn }",| &&
                       |"file":"{ file }"| &&
                       |{ bracketc }| .

      result = ls_json.

    ELSE.
      result = '{"Error":"No data found for given Invoice Number"}'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
