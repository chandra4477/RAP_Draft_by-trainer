CLASS lhc_Employee DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Employee RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Employee RESULT result.

ENDCLASS.

CLASS lhc_Employee IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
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
    IF create IS NOT INITIAL OR update IS NOT INITIAL.      MODIFY zki_employee FROM TABLE @it_table.

    ELSEIF delete IS NOT INITIAL.
      DELETE FROM zki_employee WHERE id EQ @id.
    ENDIF.


  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
