CLASS zcl_asn_integration DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    CLASS-DATA : access_token TYPE string .
    CLASS-DATA : final_message_irn TYPE string .

    CLASS-METHODS :

      get_token
        IMPORTING VALUE(documentno) TYPE string
                  file              TYPE string OPTIONAL
        RETURNING VALUE(result)     TYPE string ,
      create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ASN_INTEGRATION IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_docno TYPE string.
    lv_docno = '9201000009'.
    DATA(lv_token) = get_token( documentno = lv_docno ).
    out->write( |Token: { lv_token }| ).
  ENDMETHOD.


  METHOD create_client.       "    "
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD get_token.

    DATA : lv_string TYPE string.
    lv_string  =  zsd_tatamotr_json=>get_json_data( documentno = documentno file = file ) .

    CLEAR   access_token .
    DATA(result9)  = zsd_authent_token_tata_motr=>generate_authentication_token( documentno = documentno lv_string = lv_string
                                                                                   )  .
    access_token = result9 .

    result = access_token .

  ENDMETHOD.
ENDCLASS.
