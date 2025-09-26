CLASS lhc_Employee DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Employee RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Employee RESULT result.

    METHODS check_input FOR VALIDATE ON SAVE
      IMPORTING keys FOR Employee~check_input.
    METHODS fill_dept FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Employee~fill_dept.
    METHODS updateStatus FOR MODIFY
      IMPORTING keys FOR ACTION Employee~updateStatus RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Employee RESULT result.
    METHODS precheck_update FOR PRECHECK
      IMPORTING entities FOR UPDATE employee.

ENDCLASS.

CLASS lhc_Employee IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD check_input.
    IF keys IS NOT INITIAL.

    ENDIF.
  ENDMETHOD.

  METHOD fill_dept.
    READ ENTITY IN LOCAL MODE zki_emp
    FIELDS ( Location ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_emp)
    FAILED DATA(failed)
    REPORTED DATA(lt_reported).

    IF lt_emp IS NOT INITIAL.
      IF lt_EMP[ 1 ]-Location EQ 'India'.
        MODIFY ENTITIES OF zkI_EMP
        IN LOCAL MODE
        ENTITY Employee
        UPDATE FIELDS ( Department )
        WITH VALUE #( ( %tky = lt_emp[ 1 ]-%tky Department = 'SAP' ) ) FAILED DATA(lt_failed).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD updateStatus.
    READ ENTITY IN LOCAL MODE zki_emp
    FIELDS ( Status ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_emp)
    FAILED failed
    REPORTED reported.

    IF lt_emp IS NOT INITIAL.

      MODIFY ENTITIES OF zkI_EMP
      IN LOCAL MODE
      ENTITY Employee
      UPDATE FIELDS ( loCATION Status )
      WITH VALUE #( ( %tky = lt_emp[ 1 ]-%tky
                      Location = keys[ 1 ]-%param-location
                      Status = keys[ 1 ]-%param-status ) ).
      READ ENTITY IN LOCAL MODE zKI_EMP
      FIELDS ( Location Status ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_emp_u)
      FAILED DATA(lt_failed_u)
      REPORTED DATA(lt_reported_u).

      result = VALUE #( FOR employee IN lt_emp_u (
                                  %tky = employee-%tky
                                  %param = employee
                                                  )

                      ).

    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITY IN LOCAL MODE zki_emp
    FIELDS ( Status ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_emp)
    FAILED failed
    REPORTED reported.

    LOOP AT lt_emp ASSIGNING FIELD-SYMBOL(<fs_emp>).
      INSERT VALUE #( %tky = <fs_emp>-%tky
                      %action-updateStatus = COND #( WHEN <fs_emp>-Status EQ 'X' THEN if_abap_behv=>fc-o-disabled
                                                     ELSE if_abap_behv=>fc-o-enabled ) ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD precheck_update.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZKI_EMP DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZKI_EMP IMPLEMENTATION.

  METHOD save_modified.
    DATA : it_table TYPE TABLE OF zki_employee.
    DATA : event_data TYPE TABLE FOR EVENT zki_emp~employeeJoined.
    DATA id TYPE zki_emp-Id.
    IF create IS NOT INITIAL .
      id = create-employee[ 1 ]-id.

    ELSEIF  update IS NOT INITIAL.
      id = update-employee[ 1 ]-id.
    ELSEIF delete IS NOT INITIAL.
      id = delete-employee[ 1 ]-id.
    ENDIF.

    READ ENTITY IN LOCAL MODE zki_emp
   ALL FIELDS WITH  VALUE #( ( Id = id ) )
   RESULT DATA(it_result)
   FAILED DATA(it_failed).

    IF it_result IS NOT INITIAL.
      it_table = CORRESPONDING #( it_result MAPPING
                                    id = Id
                                    lastchangedat = Lastchangedat
                                    department = Department
                                    name = Name
                                    location = Location
                                    locallastchangedat = Locallastchangedat
                                    ).
    ENDIF.
    IF create IS NOT INITIAL OR update IS NOT INITIAL.

      MODIFY zki_employee FROM TABLE @it_table.
      APPEND VALUE #( id = id ) TO event_data.
      RAISE ENTITY EVENT zki_emp~employeeJoined FROM event_data.
    ELSEIF delete IS NOT INITIAL.
      DELETE FROM zki_employee WHERE id EQ @id.
    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
