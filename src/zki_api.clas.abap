CLASS zki_api DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.
    TYPES : tt_entities        TYPE TABLE FOR CREATE zki_emp_um\\employee,
            tt_mapped          TYPE RESPONSE FOR MAPPED EARLY zki_emp_um,
            tt_failed          TYPE RESPONSE FOR FAILED EARLY zki_emp_um,
            tt_reported        TYPE RESPONSE FOR REPORTED EARLY zki_emp_um,
            tt_reported_save   TYPE RESPONSE FOR REPORTED LATE zki_emp_um,
            tt_entities_update TYPE TABLE FOR UPDATE zki_emp_um\\employee,
            tt_keys_delete     TYPE TABLE FOR DELETE zki_emp_um\\employee,
            tt_keys_read       TYPE TABLE FOR READ IMPORT zki_emp_um\\employee,
            tt_result          TYPE TABLE FOR READ RESULT zki_emp_um\\employee.
    CLASS-METHODS:
      get_instance
        RETURNING
          VALUE(ro_instance) TYPE REF TO zki_api.
    METHODS :    earlynumbering_create  IMPORTING entities TYPE tt_ENTITIES
                                        CHANGING  mapped   TYPE tt_mapped
                                                  failed   TYPE tt_failed
                                                  reported TYPE tt_reported
                                        RAISING
                                          cx_uuid_error.

    METHODS create
      IMPORTING entities TYPE tt_enTITIES
      CHANGING  mapped   TYPE tt_mapped
                failed   TYPE tt_failed
                reported TYPE tt_rEPORTED.

    METHODS : update
      IMPORTING entities TYPE tt_entities_update
      CHANGING  mapped   TYPE tt_mapped
                failed   TYPE tt_failed
                reported TYPE tt_reported.

    METHODS : delete
      IMPORTING keys     TYPE tt_keys_delete
      CHANGING  mapped   TYPE tt_mapped
                failed   TYPE tt_failed
                reported TYPE tt_reported.

    METHODS : read
      IMPORTING keys     TYPE tt_keys_read
      CHANGING  result   TYPE tt_result
                failed   TYPE tt_failed
                reported TYPE tt_reported.

    METHODS save
      CHANGING reported TYPE tt_reported_save.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA : mo_instance      TYPE REF TO zki_api,
                 gt_employees     TYPE TABLE OF zki_employee,
                 gt_employees_del TYPE TABLE OF zki_employee.
ENDCLASS.



CLASS zki_api IMPLEMENTATION.
  METHOD get_instance.
    mo_iNSTANCE = ro_INSTANCE = COND #( WHEN mo_instance IS BOUND
                                        THEN mo_INSTANCE
                                        ELSE NEW #(  )
                                      ).
  ENDMETHOD.

  METHOD earlynumbering_create.
    DATA(newID) = cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ).
    mapped-employee = VALUE #( (  %cid = entities[ 1 ]-%cid
                              %is_draft = entities[ 1 ]-%is_draft
                              id = newID )
                             ).

  ENDMETHOD.

  METHOD create.
    gt_employees = CORRESPONDING #( entities ).
    IF gt_EMPLOYEES IS NOT INITIAL.
      GET TIME STAMP FIELD DATA(tsl).
      gt_EMPLOYEES[ 1 ]-lastchangedat = tsl.
      gt_emPLOYEES[ 1 ]-locallastchangedat = tsl.
    ENDIF.

  ENDMETHOD.

  METHOD save.
    IF gt_employees IS NOT INITIAL.
      MODIFY zki_employee FROM TABLE @gt_employees.
    ENDIF.
    IF gt_employees_del IS NOT INITIAL.
      DELETE zki_employee FROM TABLE @gt_employees_del.
    ENDIF.
  ENDMETHOD.

  METHOD delete.
    SELECT * FROM zki_employee  FOR ALL ENTRIES IN @keys WHERE id = @keys-Id INTO TABLE @gt_employees_del.
  ENDMETHOD.

  METHOD update.
    gt_employees = CORRESPONDING #( entities ).
    IF gt_EMPLOYEES IS NOT INITIAL.
      GET TIME STAMP FIELD DATA(tsl).
      gt_EMPLOYEES[ 1 ]-lastchangedat = tsl.
      gt_emPLOYEES[ 1 ]-locallastchangedat = tsl.
    ENDIF.

  ENDMETHOD.

  METHOD read.
    SELECT * FROM zki_employee  FOR ALL ENTRIES IN @keys WHERE id EQ @keys-id INTO TABLE @DATA(it_emp).
    result = CORRESPONDING #( it_emp ).
  ENDMETHOD.

ENDCLASS.
