public class CartaDeCreditoTriggerHandler {
    public void onAfterInsert (List<Carta_de_Credito__c> cartasDeCredito, Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito) {
        Log log = new Log();
        List<Carta_de_Credito__c> cartas = new List<Carta_de_Credito__c>();
        CaseRepository caseRepo = new CaseRepository();
        List<Id> ids = new List<Id>();

        for (Carta_de_Credito__c c : cartasDeCredito) {
            ids.add(c.Caso__c);
        }

        Map<Id, Case> casoPorCarta = new Map<Id, Case>(caseRepo.obterPorIds(ids));

        List<Gerar_PDF_Event__e> gerarPdfList = new List<Gerar_PDF_Event__e>();

        for (Carta_de_Credito__c carta : cartasDeCredito) {
            Case caso = casoPorCarta.get(carta.Caso__c);
            if (caso.RecordTypeId != CasoTipoDeRegistro.CANCELAMENTO_ASSINATURA) {
                cartas.add(carta);

                Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
                event.Carta_de_credito_ID__c = carta.Id;
                gerarPdfList.add(event);
            }
        }

        if (!cartas.isEmpty()) {
            Eventbus.publish(gerarPdfList);

            CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoSAPUseCase = new CriarCartaDeCreditoSAPUseCase(
                new CartaDeCreditoRepository(),
                new CriarCartaDeCreditoSAPCallout(log),
                new ReconciliacaoSAPCallOut(log),
                log
            );

            List<Carta_de_Credito__c> cartasFilterSAP = new List<Carta_de_Credito__c>();
            for (Carta_de_Credito__c cc : cartas) {
                if (cc.Origem__c != CartaDeCreditoPickListsValues.COMPLEMENTO_RESERVA) { cartasFilterSAP.add(cc); }
            }

            if (!cartasFilterSAP.isEmpty()) { criarCartaDeCreditoSAPUseCase.executar(cartasFilterSAP); }
        }
    }
}