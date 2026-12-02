@AbapCatalog: {
    dataMaintenance: #RESTRICTED,
    viewEnhancementCategory: [ #PROJECTION_LIST ],
    extensibility.dataSources: [ 'Employee' ],
    extensibility.elementSuffix: 'ZEM'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee (Query)'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity Z15_C_EMPLOYEEQUERYP
    with parameters
        p_target_curr : /dmo/currency_code,
        
        @Environment.systemField: #SYSTEM_DATE
        P_date        : abap.dats
    as select from Z15_R_EMPLOYEE as Employee
{
  key EmployeeId,
      FirstName,
      LastName,
      DepartmentId,

      _Department.Description as DepartmentDescription,
//      _Department._Assistant.LastName as AssistantName,
      concat_with_space(_Department._Assistant.FirstName, 
                        _Department._Assistant.LastName, 1) as AssistantName,

      
      case EmployeeId
        when _Department.HeadId     then 'H'
        when _Department.AssistantId then 'A'
        else ' '
      end as EmployeeRole,
      
//     cast('USD' as /dmo/currency_code) as CurrencyCodeUSD,
      $parameters.p_target_curr as CurrencyCode,
          
      
      @Semantics.amount.currencyCode: 'CurrencyCode'
      currency_conversion(amount             => AnnualSalary,
                          source_currency    => CurrencyCode,
                          target_currency    => $projection.CurrencyCode,
                          exchange_rate_date => $parameters.P_date, error_handling => 'SET_TO_NULL'
                          ) as AnnualSalaryConverted,
      
      
      @Semantics.amount.currencyCode: 'CurrencyCode'
      cast( $projection.AnnualSalaryConverted as abap.fltp ) / 12.0 as MonthlySalaryConverted,
//      CurrencyCode,

      
      /* Associations */
      division(dats_days_between(EntryDate, $parameters.P_date), 365, 1) as CompanyAffiliation,
      _Department
}
