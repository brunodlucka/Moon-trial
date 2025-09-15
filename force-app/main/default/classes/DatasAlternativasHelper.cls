public with sharing class DatasAlternativasHelper {

    @AuraEnabled(cacheable=true)
    public static DatasAlternativasDTO obterDatasAlternativas(Date dataCheckIn, Date dataCheckOut) {

        DatasAlternativasDTO datasDTO = new DatasAlternativasDTO();

        if (dataCheckIn == null || dataCheckOut == null) return datasDTO;

        try {
            Integer quantidadeDias = dataCheckIn.daysBetween(dataCheckOut);
            Integer limiteCheckIn = ConfiguracaoEmpresaUtils.obterLimiteAlternativoCheckIn();
            Integer limiteCheckOut = ConfiguracaoEmpresaUtils.obterLimiteAlternativoCheckOut();

            if(limiteCheckIn != null){
                Integer valorParaSubtrair = quantidadeDias + limiteCheckIn;
                datasDTO.dataCheckinAlternativoUm = dataCheckIn.addDays(-valorParaSubtrair);
                datasDTO.dataCheckOutAlternativoUm = datasDTO.dataCheckinAlternativoUm.addDays(quantidadeDias);

                if(datasDTO.dataCheckinAlternativoUm < Date.today() || datasDTO.dataCheckOutAlternativoUm < Date.today()){
                    datasDTO.dataCheckinAlternativoUm = null;
                    datasDTO.dataCheckOutAlternativoUm = null;
                }
            }

            if(limiteCheckOut != null){
                Integer valorParaSomar = quantidadeDias + limiteCheckOut;
                datasDTO.dataCheckinAlternativoDois = dataCheckOut.addDays(1);
                datasDTO.dataCheckOutAlternativoDois = dataCheckOut.addDays(valorParaSomar);
            }

        } catch (Exception ex) {
            datasDTO.erro = ex.getMessage();
            Log log = new Log();
            log.excecao(ex);
        }
        
        return datasDTO;
        
    }

    public class DatasAlternativasDTO {
        @AuraEnabled public Date dataCheckinAlternativoUm {get; set;}
        @AuraEnabled public Date dataCheckOutAlternativoUm {get; set;}
        @AuraEnabled public Date dataCheckinAlternativoDois {get; set;}
        @AuraEnabled public Date dataCheckOutAlternativoDois {get; set;}
        @AuraEnabled public String erro;
    }

}