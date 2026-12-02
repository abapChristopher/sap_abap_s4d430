@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Department Query'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z15_C_DEPARTMENTQUERY
    with parameters
        p_target_curr : /dmo/currency_code,
        @EndUserText.label: 'Date of evaluation'
        @Environment.systemField: #SYSTEM_DATE
        P_date        : abap.dats
    as select from Z15_C_EMPLOYEEQUERYP( 
                p_target_curr : $parameters.p_target_curr, 
                P_date        :  $parameters.P_date) as e
              right outer join Z15_R_DEPARTMENT as d
              on e.DepartmentId = d.Id
{
  d.Id,
  d.Description,
  avg( e.CompanyAffiliation as abap.dec(11,1) ) as AverageAffiliation,
  @Semantics.amount.currencyCode: 'CurrencyCode'
  sum( e.AnnualSalaryConverted ) as TotalSalary,
  e.CurrencyCode
}
group by
    d.Id,
    d.Description,
    e.CurrencyCode

