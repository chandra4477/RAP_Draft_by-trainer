CLASS lhc_Employee DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Employee RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Employee RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Employee.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE Employee.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Employee.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Employee.

    METHODS read FOR READ
      IMPORTING keys FOR READ Employee RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Employee.

ENDCLASS.

CLASS lhc_Employee IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD create.
    zki_api=>get_instance(  )->create(
      EXPORTING
        entities = entities
      CHANGING
        mapped   = mapped
        failed   = failed
        reported = reported
    ).
  ENDMETHOD.

  METHOD earlynumbering_create.
    zki_api=>get_instance(  )->earlynumbering_create(
      EXPORTING
        entities = entities
      CHANGING
        mapped   = mapped
        failed   = failed
        reported = reported
    )..
  ENDMETHOD.

  METHOD update.
    zki_api=>get_instance(  )->update(
      EXPORTING
        entities = entities
      CHANGING
        mapped   = mapped
        failed   = failed
        reported = reported
    ).
  ENDMETHOD.

  METHOD delete.
    zki_api=>get_instance(  )->delete(
        EXPORTING
          keys     = keys
        CHANGING
          mapped   = mapped
          failed   = failed
          reported = reported
      ).
  ENDMETHOD.

  METHOD read.
    zki_api=>get_instance(  )->read(
      EXPORTING
        keys     = keys
      CHANGING
        result   = result
        failed   = failed
        reported = reported
    ).
  ENDMETHOD.

  METHOD lock.
    TRY.
        DATA(o_lock) = cl_abap_lock_object_factory=>get_instance( iv_name = 'EZ_EMPLOYEE' ).
      CATCH cx_abap_lock_failure INTO DATA(error).
        RAISE SHORTDUMP error.

    ENDTRY.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      TRY.
          o_LOCK->enqueue(
            it_parameter = VALUE #( ( name = 'ID' value = REF #( <key>-id ) ) )
          ).
        CATCH cx_abap_foreign_lock INTO DATA(foreign_lock).
          APPEND CORRESPONDING #( <key> ) TO failed-employee.
          APPEND VALUE #( id = <key>-id
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                          text = foreign_lock->get_text( )

                                                       )

                        ) TO reported-employee.
        CATCH cx_abap_lock_failure INTO error.
          RAISE SHORTDUMP error.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZKI_EMP_UM DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZKI_EMP_UM IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    zki_api=>get_instance(  )->save(
      CHANGING
        reported = reported
    ).
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
