global class GerenciaFaturaVindiBotController {

    private static final String CONSULTAR = 'CONSULTAR';
    private static final String BOLETO = 'BOLETO';
    private static final String EXTRATO = 'EXTRATO';

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();

        try {
            BotInputs input = inputs.get(0);
            Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(input.idConta);
            GerenciaFaturaVindiUseCase faturaVindiUseCase = new GerenciaFaturaVindiUseCase();

            if(CONSULTAR.equalsIgnoreCase(input.tipoOperacao)) {
                GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFaturaDTO = faturaVindiUseCase.consultarFaturas(contratoPai.Id);
                botOutput.converterDa(detalhesFaturaDTO);
                botOutputs.add(botOutput);
            }

            else if(BOLETO.equalsIgnoreCase(input.tipoOperacao)) {
                if(String.isBlank(input.faturaEscolhida.idCobrancaAberta)) {return botOutputs;}

                GerenciaFaturaVindiUseCase.CobrancaDTO cobrancaDTO = faturaVindiUseCase.reemitirCobranca(input.faturaEscolhida, contratoPai.Id);
                botOutput.converterDa(cobrancaDTO);
                botOutputs.add(botOutput);
            }

            else if(EXTRATO.equalsIgnoreCase(input.tipoOperacao)) {
                Account conta = new AccountRepository().obterPorId(input.idConta);
                Boolean enviadoComSucesso = faturaVindiUseCase.enviarExtratoPorEmail(conta);
                botOutput.enviadoComSucesso = enviadoComSucesso;
                botOutputs.add(botOutput);
            }

        } catch (Exception e) {
            new Log().excecao(e);
        }

        return botOutputs;
    }

    global class BotInputs {
        @InvocableVariable
        public Id idConta;

        @InvocableVariable (label = 'Digite CONSULTAR, BOLETO ou EXTRATO')
        public String tipoOperacao;

        @InvocableVariable (label = 'Fatura escolhida')
        public GerenciaFaturaVindiUseCase.FaturaDTO faturaEscolhida;
    }

    global class BotOutputs {

        @InvocableVariable (label = 'Lista de faturas')
        global List<GerenciaFaturaVindiUseCase.FaturaDTO> faturas;

        @InvocableVariable (label = 'Link do boleto')
        global String urlBoleto;

        @InvocableVariable (label = 'Lista de faturas em aberto')
        global List<GerenciaFaturaVindiUseCase.FaturaDTO> faturasEmAberto;

        @InvocableVariable (label = 'E-mail enviado com sucesso?')
        public Boolean enviadoComSucesso;

        public BotOutputs() {
            this.faturasEmAberto = new List<GerenciaFaturaVindiUseCase.FaturaDTO>();
        }

        public void converterDa(GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFaturaDTO) {
            this.faturas = detalhesFaturaDTO.faturas;
            setFaturasEmAberto();
        }

        public void setFaturasEmAberto() {
            for(GerenciaFaturaVindiUseCase.FaturaDTO fatura : this.faturas) {
                if(fatura.isFaturaEmAberto()) {
                    this.faturasEmAberto.add(fatura);
                }
            }
        }

        public void converterDa(GerenciaFaturaVindiUseCase.CobrancaDTO cobrancaDTO) {
            this.urlBoleto = cobrancaDTO.urlBoleto;
        }
    }
}