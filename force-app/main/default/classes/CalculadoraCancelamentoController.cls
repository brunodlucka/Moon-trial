/**
 * Controller utilizada para receber as assinaturas que serão canceladas pelo flow [Caso - Screen Flow - Cancelamento de assinaturas] 
 * Finalidade: Repassar essa lista de assinaturas para a CalculadoraCancelamentoUseCase realizar os cálculos 
 *             e no final totalizar todos os valores para devolver ao flow.
 * Autor: Leonardo Barão
 * Data: 04/09/2023
 */
public with sharing class CalculadoraCancelamentoController {

    @InvocableMethod
    public static List<FlowOutputs> calcular(List<FlowInputs> inputs) {
        Log log = new Log();

        SubscriptionRepository subRepo = new SubscriptionRepository();
        AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout(log);

        List<FlowOutputs> listOutput = new List<FlowOutputs>();
        List<SBQQ__Subscription__c> listAssinaturas = new List<SBQQ__Subscription__c>();
        Set<Id> assinaturaIds = new Set<Id>();
        Map<Id, SBQQ__Subscription__c> mapAssinaturas = new Map<Id, SBQQ__Subscription__c>();
        Map<Id, Integer> mapAssinaturasCiclos = new Map<Id, Integer>();

        FlowInputs input = inputs.get(0);

        try {
            for (CalculadoraCancelamentoModel calcModel : input.calculadoraCancelamentoListModel) {
                assinaturaIds.add(calcModel.assinatura.Id);
            }

            listAssinaturas = subRepo.obterPorId(assinaturaIds);

            for (SBQQ__Subscription__c assinaturaEnriquecida : listAssinaturas) {
                if (String.IsEmpty(obterProductItemVindiId(assinaturaEnriquecida))) { 
                    throw new GenericException(String.format('Não foi possível obter o Id Vindi Item da assinatura [{0}].', 
                                                new List<String> { assinaturaEnriquecida.Name })); 
                }

                mapAssinaturas.put(assinaturaEnriquecida.Id, assinaturaEnriquecida);
            }

            String assinaturaVindiId = obterAssinaturaVindiId(listAssinaturas[0]);

            if (String.IsEmpty(assinaturaVindiId)) { throw new GenericException('Não foi possível obter o Id Assinatura Vindi da conta.'); }

            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);

            Map<Integer, Integer> mapSubsCiclos = new Map<Integer, Integer>();
            for (AssinaturaVindiCallout.ProductItem prdItem : response.product_items) {
                mapSubsCiclos.put(prdItem.id, prdItem.cycles);
            }

            Map<String, Integer> faturasPagasMap = preencherFaturasPagas(assinaturaVindiId, log);
            

            for (CalculadoraCancelamentoModel calcModel : input.calculadoraCancelamentoListModel) {
                SBQQ__Subscription__c assinatura = mapAssinaturas.get(calcModel.assinatura.Id);
                String productItemVindiId = assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;
                AssinaturaVindiCallout.ProductItem productItem = response.obterProductItem(productItemVindiId);

                if (productItem == null) { 
                    throw new GenericException(String.format('O Id Vindi Item [{0}] da assinatura [{1}] não foi encontrado na Vindi.', 
                                                new List<String> { productItemVindiId, assinatura.Name }));
                }

                calcModel.assinatura = assinatura; // enriquece o objeto de assinatura que foi recebido do flow.
                calcModel.cicloAtual = faturasPagasMap.containsKey(productItemVindiId) ? faturasPagasMap.get(productItemVindiId) : 0;
                calcModel.totalCiclos = productItem.cycles;
                mapAssinaturasCiclos.put(assinatura.Id, productItem.cycles);
            }

            CalculadoraCancelamentoUseCase calculadora = new CalculadoraCancelamentoUseCase(log, input.calculadoraCancelamentoListModel, mapAssinaturasCiclos, input.isentarMultaNaoCompensatoria, assinaturaVindiId);
            calculadora.setMapSubsCiclos(mapSubsCiclos);
            calculadora.calcularCancelamento();

            FlowOutputs flowOutputs = preencheTotaisDaCalculadoraDeCancelamento(input.calculadoraCancelamentoListModel);
            listOutput.add(flowOutputs);
        } catch (Exception ex) {
            System.debug('Erro -> ' + ex.getMessage());
            System.debug('StackTrace -> ' + ex.getStackTraceString());
            FlowOutputs flowOutputs = new FlowOutputs();
            flowOutputs.mensagemDeErro = ex.getMessage();
            listOutput.add(flowOutputs);
            log.excecaoSemSalvar(ex);
        } finally {
            log.setContaId(obterIdDaConta(input));
            log.salvar();
        }

        return listOutput;
    }

    public static Map<String, Integer> preencherFaturasPagas(String assinaturaVindiId, Log log){

         FaturaVindiCallout faturaCallOut = new FaturaVindiCallout(log);

        Map<String, Integer> faturasPagasMap = new Map<String, Integer>();

        String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { assinaturaVindiId });
        FaturaVindiCallout.BillResponse billResponse = faturaCallOut.consultarFaturasVindi(consultaUrl);

        for(FaturaVindiCallout.Bill bill : billResponse.bills) {
            for(FaturaVindiCallout.BillItem billItem : bill.bill_items) {

                if(billItem.amount != null && Decimal.ValueOf(billItem.amount) > 0){
                    if(faturasPagasMap.containsKey( billItem.product_item.Id)){
                        faturasPagasMap.put(billItem.product_item.Id, faturasPagasMap.get(billItem.product_item.Id) + 1);
                    }else{
                        faturasPagasMap.put(billItem.product_item.Id, 1);
                    }
                }
            }
        }

        return faturasPagasMap;

    }

    private static Id obterIdDaConta(FlowInputs input) {
        return input?.calculadoraCancelamentoListModel[0]?.assinatura?.SBQQ__Account__c;
    }

    private static String obterAssinaturaVindiId(SBQQ__Subscription__c assinatura) {
        return assinatura?.SBQQ__Account__r?.Id_Assinatura_Vindi__c;
    }

    private static String obterProductItemVindiId(SBQQ__Subscription__c assinatura) {
        return assinatura?.SBQQ__OriginalQuoteLine__r?.IdVindiItemAssinatura__c;
    }

    private static FlowOutputs preencheTotaisDaCalculadoraDeCancelamento(List<CalculadoraCancelamentoModel> listModelCalculadora) {
        FlowOutputs outPut = new FlowOutputs();
        outPut.calculadoraCancelamentoListModel = new List<CalculadoraCancelamentoModel>();

        outPut.debitosPendentesTotal = 0;
        outPut.multaNaoCompensatoriaTotal = 0;
        outPut.valorDiariasUtilizadasTotal = 0;
        outPut.valorPagoTotal = 0;
        outPut.saldoFinalTotal = 0;

        for (CalculadoraCancelamentoModel calcModel : listModelCalculadora) {
            outPut.calculadoraCancelamentoListModel.add(calcModel);

            outPut.debitosPendentesTotal += calcModel.debitosPendentes;
            outPut.multaNaoCompensatoriaTotal += calcModel.multaNaoCompensatoria;
            outPut.valorDiariasUtilizadasTotal += calcModel.valorDiariasUtilizadas;
            outPut.valorPagoTotal += calcModel.valorPago;
            outPut.saldoFinalTotal += calcModel.saldoFinal;
        }

        return outPut;
    }

    public class FlowInputs {
        @InvocableVariable
        public List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel;

        @InvocableVariable
        public Boolean isentarMultaNaoCompensatoria;
    }

    public class FlowOutputs {
        @InvocableVariable
        public List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel;

        @InvocableVariable
        public Decimal debitosPendentesTotal;

        @InvocableVariable
        public Decimal multaNaoCompensatoriaTotal;

        @InvocableVariable
        public Decimal valorDiariasUtilizadasTotal;

        @InvocableVariable
        public Decimal valorPagoTotal;

        @InvocableVariable
        public Decimal saldoFinalTotal;

        @InvocableVariable
        public String mensagemDeErro;
    }
}