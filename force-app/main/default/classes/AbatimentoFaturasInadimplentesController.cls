// Teste -> AbatimentoFaturasInadimplentesTest
global without sharing class AbatimentoFaturasInadimplentesController {
    
    @InvocableMethod
    public static List<FlowOutputs> obterFaturasEmAtraso(List<FlowInputs> inputs) {
        List<FlowOutputs> flowOutputsList = new List<FlowOutputs>();
        FlowOutputs flowOutputs = new FlowOutputs();
        FlowInputs flowInputs = inputs.get(0);

        if(flowInputs.tipoOperacao == 'Consulta Elegibilidade' && String.isNotBlank(flowInputs.assinaturaVindiId)){

            String assinaturaVindiId = flowInputs.assinaturaVindiId;
            FaturaVindiCallout.BillResponse billResponse = new FaturaVindiCallout.BillResponse();

            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            billResponse = faturaVindiCallout.consultarFaturasEmAbertoPorAssinatura(assinaturaVindiId);
            
            flowOutputs.elegivelParaAbatimento = (billResponse.bills.size() >= 2);
            flowOutputs.qtdFaturasEmAberto = billResponse.bills.size();
            flowOutputs.valorTotalEmAberto = 0;

            for(FaturaVindiCallout.BillExtension fatura : billResponse.bills) {
                flowOutputs.valorTotalEmAberto  += Decimal.valueOf(fatura.amount);
            }

            flowOutputsList.add(flowOutputs);

        }

        return flowOutputsList;
    }

    global class FlowInputs {
        @InvocableVariable  (label = 'Assinatura Vindi Id' required = true)
        public String assinaturaVindiId;

        @InvocableVariable  (label = 'Tipo de Operação' required = true)
        public String tipoOperacao;
    }

    global class FlowOutputs {
        @InvocableVariable (label = 'Elegivel para abatimento')
        public Boolean elegivelParaAbatimento;

        @InvocableVariable (label = 'Quantidade de Faturas em Aberto')
        public Integer qtdFaturasEmAberto;

        @InvocableVariable (label = 'Valor total em Aberto')
        public Decimal valorTotalEmAberto;
    }

}