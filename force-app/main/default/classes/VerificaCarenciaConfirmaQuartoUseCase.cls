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
        //Integer quantidadeDeQuartosEscolhidos = 0;
        // for(VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quartos: entrada.quartosEscolhidos)
        // {
        //     quantidadeDeQuartosEscolhidos += quartos.quantidade;
        // }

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
                
        System.debug('mapaCandidato ' + mapaCandidato);
        for(VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quartoSelecionado : entrada.quartosSelecionados) {
            for(VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa : quartoSelecionado.tarifas) {
                List<VerificaCarenciaConfirmaQuartoController.TarifasDTO> tarifaAux = new List<VerificaCarenciaConfirmaQuartoController.TarifasDTO>();
                tarifaAux.addAll(mapaCandidato.get(tarifa.Rph));
                if(tarifaAux.size()>1) {
                    System.debug('CAIU NA EXCESSAO');
                    throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
                }
            }

        } 
    
        System.debug('EntradaDTO entrada ' + entrada.quartosSelecionados);
        System.debug('quantidadeDeConfiguracaoDeHospedes ' + entrada.hospedesDosQuartos.size());
        Integer quantidadeDeConfiguracaoDeHospedes = entrada.hospedesDosQuartos.size();

        // Boolean quartoComportaHospedes;

        // for(Integer i=0; i<entrada.quartosSelecionados.size(); i++) {
        //     quartoComportaHospedes = null;
        //     //System.debug('quartoComportaHospedes ' + quartoComportaHospedes);
        //     for(Integer j=0; j<entrada.hospedesDosQuartos.size() ; j++) {
        //         System.debug('quartoComportaHospedes ' + quartoComportaHospedes);
        //         System.debug('j ' + j);
        //         System.debug('j size ' + entrada.hospedesDosQuartos.size());
        //         if(quartoComportaHospedes != false && j != entrada.hospedesDosQuartos.size()-1){
        //             for(Integer k=0; k<entrada.quartosSelecionados[i].tarifas.size(); k++) {
        //                 System.debug('hospede.adultos ' + entrada.hospedesDosQuartos[j].adultos);
        //                 System.debug('(tarifas[k].Adultos ' + entrada.quartosSelecionados[i].tarifas[k].Adultos);
        //                 System.debug('hospede.criancas ' + entrada.hospedesDosQuartos[j].criancas.size());
        //                 System.debug('(tarifas[k].criancas ' + entrada.quartosSelecionados[i].tarifas[k].Criancas);
        //                 if(entrada.quartosSelecionados[i].tarifas[k].Adultos == entrada.hospedesDosQuartos[j].adultos && entrada.quartosSelecionados[i].tarifas[k].Criancas == entrada.hospedesDosQuartos[j].criancas.size()) {
        //                     quartoComportaHospedes = true;
        //                     break;
        //                 }
        //                 quartoComportaHospedes = false;
        //             }
        //         }
        //         if(quartoComportaHospedes == false && j == entrada.hospedesDosQuartos.size()-1){
        //             System.debug('Caiu no false');
        //              throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
        //         }
        //     }
        // } 

        // if(!quartoComportaHospedes) {
        //     System.debug('Caiu no quartoComportaHospedes');
        //     throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
        // }

        // if(entrada.quantidadeDeQuartos > quantidadeDeConfiguracaoDeHospedes) 
        // {
        //     throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeQuartosSelecionadosSuperior);
        // }
		
        if(entrada.quantidadeDeQuartos < quantidadeDeConfiguracaoDeHospedes) 
        {
            System.debug('entrada.quantidadeDeQuartos ' + entrada.quantidadeDeQuartos);
             System.debug('quantidadeDeConfiguracaoDeHospedes ' + quantidadeDeConfiguracaoDeHospedes);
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