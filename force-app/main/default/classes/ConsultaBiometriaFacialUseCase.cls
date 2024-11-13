// Test: BatchConsultaBiometriaFacialTest, ConsultarBiometriaFacialControllerTest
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

    public Opportunity atualizaOportunidadeComResultadoBiometria(ResultadoBiometria resultado, Opportunity oportunidade){

        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.Id = oportunidade.Id;
        oportunidadeParaAtualizar.DataDeConsultaDaBiometria__c = Datetime.now();

        if(resultado != null){

            switch on resultado.status.toUpperCase() {

                when 'WAITING' {}
                
                when 'ERROR' {
                    oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.FALHA_NA_BIOMETRIA;
                    oportunidadeParaAtualizar.Descricao_de_Pendencia__c = resultado.message;
                }
                when 'DONE' {
                    oportunidadeParaAtualizar.ScoreBiometrico__c = obterScoreBiometrico(resultado.score);
                    oportunidadeParaAtualizar.StatusDaBiometriaFacial__c = OpportunityPickListsValues.CONCLUIDA;

                    switch on oportunidadeParaAtualizar.ScoreBiometrico__c.toUpperCase() {
                        when 'ALTA PROBABILIDADE' {}
                        when 'MÉDIA PROBABILIDADE' {
                            if(oportunidade.Carencia__c == '1 parcela'){
                                oportunidadeParaAtualizar.Carencia__c = '3 parcelas';
                            }
                        }
                        when 'BAIXA PROBABILIDADE' {
                            oportunidadeParaAtualizar.Motivo_do_Insucesso__c = OpportunityPickListsValues.RECUSADO_PELA_ANALISE_CREDITO;
                            oportunidadeParaAtualizar.Description = 'Biometria não aprovada';
                            oportunidadeParaAtualizar.Descricao_de_Pendencia__c = 'Biometria não aprovada';
                            oportunidadeParaAtualizar.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
                            oportunidadeParaAtualizar.Motivo_da_Recusa__c = OpportunityPickListsValues.BIOMETRIA_NAO_APROVADA;
                        }
                    }
                }
            }

        }else {
            oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.FALHA_AO_CONSULTAR;
        }

        return oportunidadeParaAtualizar;

    }

    private String obterScoreBiometrico(Decimal score){

        System.debug(' <<<<<<< score ------>>>>> '+ score);

        //Se o resultado for menor ou igual a 39: Baixa probabilidade
        //Se o resultado for maior ou igual a 40 e menor ou igual a 59: Média probabilidade
        //Se o resultado for maior ou igual a 60: Alta probabilidade

        if(score <= 39){
            return OpportunityPickListsValues.BAIXA_PROBABILIDADE;
        }
        if(score >= 40 && score <= 59){
            return OpportunityPickListsValues.MEDIA_PROBABILIDADE;
        }
        return OpportunityPickListsValues.ALTA_PROBABILIDADE;

    }

    public class ResultadoBiometria{

        public Decimal score { get; set; }
        public String status { get; set; }
        public String message { get; set; }
    }
}