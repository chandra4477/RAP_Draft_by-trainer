*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations
CLASS lcl_event_handler DEFINITION
                        INHERITING FROM cl_abap_behavior_event_handler.

   PRIVATE SECTION.
   METHODS on_employee_create FOR ENTITY EVENT
                              IMPORTING new_employees  "parameter of event
                              FOR Employee~employeeJoined.
ENDCLASS.
CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_employee_create.
    IF new_EMPLOYEES IS NOT INITIAL.

    ENDIF.
  ENDMETHOD.

ENDCLASS.
