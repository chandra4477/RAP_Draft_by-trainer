@EndUserText.label: 'abstract entity'
@Metadata.allowExtensions: true
define abstract entity zkirparam
  //with parameters parameter_name : parameter_type
{
   @EndUserText.label: 'Location'
   @UI.defaultValue: #('ELEMENT_OF_REFERENCED_ENTITY:Location' )
   location : abap.char( 20 );
      @EndUserText.label: 'Status'
   @UI.defaultValue: #('ELEMENT_OF_REFERENCED_ENTITY:Status' )

   status : abap_boolean;
    
}
