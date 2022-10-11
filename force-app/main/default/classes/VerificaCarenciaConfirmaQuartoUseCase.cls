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
        Integer quantidadeDeConfiguracaoDeHospedes = entrada.hospedesDosQuartos.size();

        Boolean quartoComportaHospedes;

        for(VerificaCarenciaConfirmaQuartoController.QuartosEscolhidosDTO quarto : entrada.quartosSelecionados) {
            quartoComportaHospedes = null;
            for(VerificaCarenciaConfirmaQuartoController.HospedesDTO hospede : entrada.hospedesDosQuartos) {
                System.debug('quartoComportaHospedes: ' + quartoComportaHospedes);
                if(quartoComportaHospedes != false){
                    for(VerificaCarenciaConfirmaQuartoController.TarifasDTO tarifa : quarto.tarifas) {
                        System.debug('hospede.adultos' + hospede.adultos);
                        System.debug('tarifa.Adultos' + tarifa.Adultos);
                        System.debug('hospede.criancas.size()' + hospede.criancas.size());
                        System.debug('tarifa.Criancas' + tarifa.Criancas);
                        if(tarifa.Adultos == hospede.adultos && tarifa.Criancas == hospede.criancas.size()) {
                            quartoComportaHospedes = true;
                            break;
                        }
                        quartoComportaHospedes = false;
                    }
                }
                else{
                     throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
                }
            }
        }

        System.debug('quartoComportaHospedes ' + quartoComportaHospedes);

        if(!quartoComportaHospedes) {
            System.debug('if(!quartoComportaHospedes)');
            throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada);
        }

        if(entrada.quantidadeDeQuartos > quantidadeDeConfiguracaoDeHospedes) 
        {
            throw new VerificaCarenciaConfirmaQuartoUseCaseException(Label.msgQuantidadeDeQuartosSelecionadosSuperior);
        }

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