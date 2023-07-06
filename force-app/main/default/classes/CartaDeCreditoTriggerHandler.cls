public class CartaDeCreditoTriggerHandler {
    public void onAfterInsert (
        List<Carta_de_Credito__c> cartasDeCredito,
        Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito
    ) {
        Log log = new Log();
        List<Carta_de_Credito__c> cartas = new List<Carta_de_Credito__c>();
        CaseRepository caseRepo = new CaseRepository();
        List<Id> ids = new List<Id>();

        for(Carta_de_Credito__c c : cartasDeCredito) {
            ids.add(c.Caso__c);
        }

        Map<Id, Case> casoPorCarta = new Map<Id, Case>(caseRepo.obterPorIds(ids));

        System.debug('CARTADECREDITOTRIGGER: onAfterInsert init ');

        Map<Id,Carta_de_Credito__c> novoMapaCartas = new Map<Id,Carta_de_Credito__c>();

        for(Carta_de_Credito__c carta : cartasDeCredito) {
            Case caso = casoPorCarta.get(carta.Caso__c);
            System.debug('caso.Assunto__r.Id_externo__c' + caso.Assunto__r.Id_externo__c);
            if(caso.Assunto__r.Id_externo__c != 'AS-0089') {
                cartas.add(carta);
                novoMapaCartas.put(carta.Id, carta);
            }
        }

        if (!cartas.isEmpty()) {
            CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoSAPUseCase = new CriarCartaDeCreditoSAPUseCase(
                new CartaDeCreditoRepository(),
                new CriarCartaDeCreditoSAPCallout(log),
                new ReconciliacaoSAPCallOut(log),
                log
            );

            criarCartaDeCreditoSAPUseCase.executar(cartas);

            CartaCreditoPdfUseCase cartaCreditoPdfUseCase = new CartaCreditoPdfUseCase(novoMapaCartas);
            cartaCreditoPdfUseCase.executar();
        }
    }
}