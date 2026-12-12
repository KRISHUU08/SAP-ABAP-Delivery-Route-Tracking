FUNCTION zkk_get_driver_deliveries.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_DRIVER_ID) TYPE  ZDRIVER_KRISH-DRIVER_ID
*"  EXPORTING
*"     REFERENCE(EV_COUNT) TYPE  I
*"     REFERENCE(ET_DELIVERIES) TYPE  ZKK_TT_DELIVERY
*"  EXCEPTIONS
*"      DRIVER_NOT_FOUND
*"----------------------------------------------------------------------

  DATA lv_id TYPE zdriver_krish-driver_id.

* 1. Check driver exists
  SELECT SINGLE driver_id
    FROM zdriver_krish
    INTO lv_id
    WHERE driver_id = iv_driver_id.

  IF sy-subrc <> 0.
    RAISE driver_not_found.
  ENDIF.

* 2. Get all deliveries of this driver
  SELECT *
    FROM zdelivery_krish
    INTO TABLE et_deliveries
    WHERE driver_id = iv_driver_id.

* 3. Count
  DESCRIBE TABLE et_deliveries LINES ev_count.



ENDFUNCTION.