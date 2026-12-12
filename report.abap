REPORT zk_delivery_report.

TYPES : BEGIN OF lty_report,
          delivery_id TYPE zkde_delievry_id,
          del_date    TYPE zkde_del_date,
          driver_name TYPE zkde_driver_name,
          vehicle_no  TYPE zkde_vehicle_no,
          route_name  TYPE zkde_route_name,
          status      TYPE zkde_status,
        END OF lty_report.

DATA: lt_report  TYPE TABLE OF lty_report,
      lwa_report TYPE lty_report.

TYPES: BEGIN OF lty_report1,
         customer    TYPE zkde_customer,
         address     TYPE zkde_address,
         driver_name TYPE zkde_driver_name,
         phone_no    TYPE zkde_phone_no,
         driver_id   TYPE zkde_driver_id,
       END OF lty_report1.

DATA: lwa_report1 TYPE lty_report1.


DATA: gv_date   TYPE zkde_del_date,
      gv_rid    TYPE zdelivery_krish-route_id,
      gv_status TYPE zkde_status,
      lv_text   TYPE char10.

DATA: lv_total     TYPE i,
      lv_pending   TYPE i,
      lv_delivered TYPE i,
      lv_failed    TYPE i.

DATA: lt_driver_del TYPE zkk_tt_delivery,
      lwa_del       TYPE zdelivery_krish,
      lv_count      TYPE i.

SELECT-OPTIONS: s_date FOR gv_date,
                s_rid FOR gv_rid,
                s_status FOR gv_status NO INTERVALS NO-EXTENSION.

START-OF-SELECTION.

  PERFORM get_data.
  PERFORM display_data.
  PERFORM display_summary.

AT LINE-SELECTION.

  SELECT SINGLE a~driver_name a~phone_no c~customer c~address a~driver_id
    FROM zdriver_krish AS a
    INNER JOIN zdelivery_krish AS c
    ON c~driver_id = a~driver_id
    INTO lwa_report1
    WHERE c~delivery_id = lwa_report-delivery_id.

  IF sy-subrc = 0.
    WRITE: / 'Delivery Details',
           / 'Delivery ID :', lwa_report-delivery_id,
           / 'Customer :', lwa_report1-customer,
           / 'Address :', lwa_report1-address,
           / 'Driver_Name :', lwa_report1-driver_name,
           / 'Phone_No :', lwa_report1-phone_no.

    CALL FUNCTION 'ZKK_GET_DRIVER_DELIVERIES'
      EXPORTING
        iv_driver_id     = lwa_report1-driver_id
      IMPORTING
        ev_count         = lv_count
        et_deliveries    = lt_driver_del
      EXCEPTIONS
        driver_not_found = 1
        OTHERS           = 2.

    IF sy-subrc = 0.
      WRITE: / 'Total deliveries of this driver:', lv_count.
      LOOP AT lt_driver_del INTO lwa_del.
        WRITE: / lwa_del-delivery_id, lwa_del-status.
      ENDLOOP.
    ELSE.
      WRITE: / 'Driver not found'.
    ENDIF.

  ELSE.
    WRITE: / 'Details not found'.

  ENDIF.

FORM get_data.

  SELECT c~delivery_id c~del_date a~driver_name a~vehicle_no
         b~route_name c~status
    FROM zdelivery_krish AS c
    INNER JOIN zdriver_krish AS a
      ON c~driver_id = a~driver_id
    INNER JOIN zroute_krish AS b
      ON c~route_id = b~route_id
    INTO TABLE lt_report
    WHERE c~del_date IN s_date
      AND b~route_id IN s_rid
      AND c~status IN s_status.

ENDFORM.

FORM display_data.

  SORT lt_report.

  IF lt_report IS INITIAL.
    WRITE: / 'Not Found'.

  ELSE.

    WRITE: / 'DELIVERY_ID' , 14 'DEL_DATE', 28 'DRIVER NAME', 42 'Vehicle No', 60 'Route Name', 83 'STATUS'.
    ULINE.

    LOOP AT lt_report INTO lwa_report.

      lv_total = lv_total + 1.

      CASE lwa_report-status.

        WHEN 'P'.
          lv_text = 'Pending'.
          FORMAT COLOR 3.
          lv_pending = lv_pending + 1.

        WHEN 'D'.
          lv_text = 'Delivered'.
          FORMAT COLOR 5.
          lv_delivered = lv_delivered + 1.

        WHEN 'F'.
          lv_text = 'Failed'.
          FORMAT COLOR 6.
          lv_failed = lv_failed + 1.
      ENDCASE.


      WRITE:   /3 lwa_report-delivery_id,
               14 lwa_report-del_date,
               30 lwa_report-driver_name,
               42 lwa_report-vehicle_no,
               60 lwa_report-route_name,
               82 lv_text.

      FORMAT RESET.

      HIDE lwa_report-delivery_id.


    ENDLOOP.
  ENDIF.

ENDFORM.

FORM display_summary.

  SKIP.
  WRITE: / 'Total      :', lv_total,
         / 'Pending    :', lv_pending,
         / 'Delivered  :', lv_delivered,
         / 'Failed     :', lv_failed.

ENDFORM.