public class VerificaCarenciaConfirmaQuartoUseCase 
{
    private  ContratoPaiRepository contratoPaiRepository;
    private CarenciaContratualUseCase carenciaContratualUseCase;

    public VerificaCarenciaConfirmaQuartoUseCase() 
    {
        this.contratoPaiRepository = new ContratoPaiRepository();
        this.carenciaContratualUseCase = new CarenciaContratualUseCase();
    }

    public Boolean estaEmCarencia(VerificaCarenciaConfirmaQuartoController.EntradaDTO entrada) 
    {
        Map<Integer,List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>> mapaCandidato =  new Map<Integer,List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>>();
        for(VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quartosSelecionado : entrada.quartosSelecionados) {
            for(VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa : quartosSelecionado.tarifas) {
                if(mapaCandidato.containsKey(tarifa.Rph)) {
                    mapaCandidato.get(tarifa.Rph).add(tarifa);
            	} else {
            	    mapaCandidato.put(tarifa.Rph, new List<VerificaCarenciaConfirmaQuartoController.TarifasDTO> {tarifa});
            	}
                
            }
        }
        for(VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quartoSelecionado : entrada.quartosSelecionados) {
            for(VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa : quartoSelecionado.tarifas) {
                List<VerificaCarenciaConfirmaQuartoController.TarifasDTO> tarifaAux = new List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>();
                tarifaAux.addAll(mapaCandidato.get(tarifa.Rph));
                if(tarifaAux.size()>1) {
                    throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
                }
            }

        } 

        Integer quantidadeDeConfiguracaoDeHospedes = entrada.hospedesDosQuartos.size();
        if(entrada.quantidadeDeQuartos < quantidadeDeConfiguracaoDeHospedes) 
        {
            throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeQuartosSelecionadosInferior);
        }


        Date checkin = entrada.dataDeCheckIn;

        Contrato_Pai__c contratoPaiAtivo = this.contratoPaiRepository.obterPor(entrada.idDaConta);

        // Retorno caso não tenha Contrato_Pai__c Ativo
        if(contratoPaiAtivo == null){ return true; }

        // Retorna caso Contrato_Pai_Ativo__c não esteja Em Carencia Contratual
        if(!contratoPaiAtivo.Em_Carencia_Contratual__c){ return false; }

        CarenciaContratualUseCase.Resultado resultado = this.carenciaContratualUseCase.verificarCumprimentoDaCarencia(contratoPaiAtivo.Id);

        // Retorna caso tenha cumprido carencia na Vindi
        if(resultado.cumpriuCarencia){ return false; }

        Date previsaoLiberacaoCarencia = contratoPaiAtivo.Previsao_Liberacao_Carencia__c;
        // Retorna caso data Checkin for maior que Previsão de Liberação da Carencia
        if(checkin >= previsaoLiberacaoCarencia){ return false; }

        return true;
    }

    public class VerificaCarenciaConfirmaQuartoUseCaseException extends Exception {}
}