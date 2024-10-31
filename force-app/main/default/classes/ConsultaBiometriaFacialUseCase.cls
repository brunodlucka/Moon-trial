public class ConsultaBiometriaFacialUseCase {
    
    public ResultadoBiometria consultar(String transactionId, String token){

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        HttpRestBuilder montador = new HttpRestBuilder();

        montador.setCustomSettings('GetBioLinkClearSaleBiometriaAPI')
                .setHeader(cabecalhos)
                .mergeEndpointField('{id}', transactionId);
        
        HttpResponse resposta = montador.send();

        if(resposta.getStatusCode() == 200){
            ResultadoBiometria resultado = (ResultadoBiometria) JSON.deserialize(resposta.getBody(), ResultadoBiometria.class);
            return resultado;
        }

        return null;
    }

    public Opportunity atualizaOportunidadeComResultadoBiometria(ResultadoBiometria resultado, String oportunidadeId){

        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.Id = oportunidadeId;
        oportunidadeParaAtualizar.DataDeConsultaDaBiometria__c = Datetime.now();

        if(resultado != null){

            switch on resultado.status.toUpperCase() {

                when 'WAITING' {}
                
                when 'ERROR' {
                    oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.FALHA_NA_BIOMETRIA;
                    oportunidadeParaAtualizar.Descricao_de_Pendencia__c = resultado.message;
                }
                when 'DONE' {
                    oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.ALTA_PROBABILIDADE;
                    oportunidadeParaAtualizar.StatusDaBiometriaFacial__c = OpportunityPickListsValues.CONCLUIDA;
                }
            }

        }else {
            oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.FALHA_AO_CONSULTAR;
        }

        return oportunidadeParaAtualizar;

    }

    public class ResultadoBiometria{

        public Decimal score { get; set; }
        public String status { get; set; }
        public String message { get; set; }
    }
}