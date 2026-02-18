CLASS zsd_authent_token_tata_motr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
    CLASS-DATA : access_token TYPE string .
    CLASS-METHODS :
      generate_authentication_token
        IMPORTING
                  documentno        TYPE string  OPTIONAL
                  lv_string         TYPE string

        RETURNING VALUE(auth_token) TYPE string ,

      create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_AUTHENT_TOKEN_TATA_MOTR IMPLEMENTATION.


  METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD generate_authentication_token.

    DATA: lv_json        TYPE string,
          lv_service_url TYPE string,
          uuid           TYPE string,
          result9        TYPE string,
          response1      TYPE REF TO if_web_http_response.

    TYPES: BEGIN OF ty_output,
             porefr TYPE string,
             slno   TYPE string,
             inv_no TYPE string,
             asnno  TYPE string,
             qty    TYPE string,
             error  TYPE string,
           END OF ty_output.

    TYPES ty_root TYPE STANDARD TABLE OF ty_output WITH EMPTY KEY.

    TYPES: BEGIN OF ty_api_response,
             output                         TYPE STANDARD TABLE OF ty_output WITH EMPTY KEY,
             digital_signature_verification TYPE string,
           END OF ty_api_response.

    DATA: ls_api_response TYPE ty_api_response.

    SELECT * FROM zsd_invoiceno_api2
               WHERE invoiceno = @documentno
               INTO TABLE @DATA(tata_motrs) .
    SORT tata_motrs ASCENDING BY invoiceno .
    READ TABLE tata_motrs INTO DATA(wa_tata) INDEX 1 .


    IF sy-sysid = 'TMO'.
      DATA gsp_url TYPE string VALUE 'https://esakha-mat-apibackend-dev.tatamotors.com/Verify_Token' .
    ELSE.
      gsp_url = 'https://esakha-mat-apibackend.tatamotors.com/Verify_Token'.
    ENDIF.

    DATA(url) = |{ gsp_url }|.

    TRY.
        DATA(client) = create_client( url ).
      CATCH cx_static_check.
        "handle exception
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_content_type( 'application/json' ).

    IF sy-sysid <> 'TMO'.
      IF wa_tata-plant = '1001'.

        lv_json = '{' &&
             '"username":"h60780s02",' &&
             '"password":"gAAAAABoBycCcNuRF6Ho8633eK_KbpGSLI9e3xKGB8CqGpsPBSlRAAWGwomWiasH4_SlTc5qWqLSj3wKHPpNvRGFaIYruKc0Yw=="' &&
             '}'.
      ELSEIF
          wa_tata-plant = '1002'.
        lv_json = '{' &&
        '"username":"h60781s01",' &&
        '"password":"gAAAAABoGzOcHQEtLA68NGjdEK7314mfA7YQcpsAUnCjTzfeef5MuyhpMZGErEQBSLZ3tVny_5WlQo8fPS19fuq4vhqUy-M3bw=="' &&
        '}'.
      ENDIF.
    ELSE.

      lv_json = '{' &&
          '"username":"t63670s01",' &&
          '"password":"gAAAAABnkHqItosn4VOj0TNMYW0hqfjzU6L7Gl1gBaTU5cGg4YXA8dqrzCB2aeSgLasAa6s1iOCOag8hklTA5jGcxcuWQ3sHPQ=="' &&
          '}'.
    ENDIF.

    req->set_text( lv_json ).

    TRY.
        DATA(response) = client->execute( if_web_http_client=>post )->get_text(  ).
      CATCH cx_web_http_client_error cx_web_message_error.
        "handle exception
        RETURN.
    ENDTRY.

    TRY.
        client->close(  ).
      CATCH cx_web_http_client_error.
        "handle exception
    ENDTRY.

    REPLACE ALL OCCURRENCES OF '{"token":"' IN response WITH ''.
    REPLACE ALL OCCURRENCES OF '"}' IN response WITH ''.

    access_token = response .

    IF sy-sysid = 'TMO'.
      lv_service_url = 'https://esakha-mat-apibackend-dev.tatamotors.com/ASN_Creation'.
    ELSE.
      lv_service_url = 'https://esakha-mat-apibackend.tatamotors.com/ASN_Creation' .
    ENDIF.

    TRY .
        uuid = cl_system_uuid=>create_uuid_x16_static(  ).

      CATCH cx_static_check.
    ENDTRY .

    DATA(url1) = |{ lv_service_url }|.

    TRY .
        DATA(client1) = zsd_authent_token_tata_motr=>create_client( url1 ).
        DATA(req1) = client1->get_http_request(  ).
      CATCH cx_static_check.
    ENDTRY .

    CONCATENATE 'Bearer' access_token INTO access_token SEPARATED BY space.

    req1->set_header_field( i_name = 'Authorization' i_value = access_token ).
    req1->set_content_type( 'application/json' ).
    req1->set_text( lv_string ) .

    response1 = client1->execute( if_web_http_client=>post ).

    TRY.
        result9 = response1->get_text( ).

        TRY.
            /ui2/cl_json=>deserialize(
              EXPORTING
                json = result9
              CHANGING
                data = ls_api_response
            ).
          CATCH cx_root INTO DATA(lx_json_err).
            auth_token = |JSON Parse Error: { lx_json_err->get_text( ) }|.
            RETURN.
        ENDTRY.

        LOOP AT ls_api_response-output INTO DATA(ls_output_line).

          DATA : ls_billdoc_status TYPE zbilldoc_status.

          DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).
          DATA(lv_today_date) = cl_abap_context_info=>get_system_date( ).
          DATA(lv_today_time) = cl_abap_context_info=>get_system_time( ).

          IF ls_output_line-asnno IS NOT INITIAL.
            ls_billdoc_status = VALUE #( billingdocument = documentno
                                               asn       = ls_output_line-asnno
                                               status    = 'Completed'
                                               createdby = lv_user
                                               createdon = lv_today_date
                                               createdat = lv_today_time ).


            MODIFY zbilldoc_status FROM @ls_billdoc_status.

            IF sy-subrc = 0.
              COMMIT WORK.
            ENDIF.
          ENDIF.
        ENDLOOP.
    ENDTRY.

    auth_token = result9.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

  ENDMETHOD.
ENDCLASS.
