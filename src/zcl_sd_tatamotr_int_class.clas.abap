CLASS zcl_sd_tatamotr_int_class DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES : BEGIN OF  ty_attachment,
              documentno TYPE string,
              file       TYPE string,
            END OF ty_attachment.

    CLASS-DATA tab1 TYPE ty_attachment.


    DATA it_data TYPE ty_attachment.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SD_TATAMOTR_INT_CLASS IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: documentno TYPE string,
          file       TYPE string,
          doc        TYPE string.

    DATA: lv_body TYPE string.
    DATA(req) = request->get_form_fields(  ).

    lv_body = request->get_text( ).
    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
    xco_cp_json=>data->from_string( lv_body )->write_to( REF #( it_data ) ).

    documentno = it_data-documentno.
    file       = it_data-file.
    doc = |{ documentno ALPHA = IN }| .

    DATA(review)  =  zcl_asn_integration=>get_token( documentno  = doc file = file ) .
    response->set_text( review ).


  ENDMETHOD.
ENDCLASS.
