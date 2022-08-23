global class AgendarSincronizacaoHotelaria {
    private ObterEstadosOmnibeesUseCase obterEstadosUseCase;
    
    public AgendarSincronizacaoHotelaria () {
        this.obterEstadosUseCase = new ObterEstadosOmnibeesUseCase(
            new ObterEstadosCalloutOmnibees()
        );
    }

    private String obterExpressaoDoAgendamento () {
        return '0 0 0 1 * ? *';
    }

    public void agendar (String nomeDoAgendamento) {
        String expressaoDoAgendamento = obterExpressaoDoAgendamento();
        
        List<Integer> codigosDosEstados = obterEstadosUseCase.executar();
        
        System.schedule(nomeDoAgendamento, expressaoDoAgendamento, new SincronizacaoHotelariaAgendada(codigosDosEstados));
    }
}