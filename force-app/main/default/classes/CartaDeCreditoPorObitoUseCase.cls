public class CartaDeCreditoPorObitoUseCase {

    public List<String> cartasDeCreditoIds;
    public List<Carta_de_Credito__c> cartasDeCredito;
    
    public CartaDeCreditoPorObitoUseCase(List<String> cartasDeCreditoIds, List<Carta_de_Credito__c> cartasDeCredito) {
        this.cartasDeCreditoIds = cartasDeCreditoIds;
        this.cartasDeCredito = cartasDeCredito;
    }

    public void criarCartaDeCreditoSAP(){
        CartaDeCreditoPorObitoUseCase.criarCartaDeCreditoSAPAsync(cartasDeCreditoIds);
    }

    public void cancelarCartaDeCreditoSAP(){
        Map<String,String> IdDocEntryMap = new Map<String,String>();

        System.debug('<<<<<cancelarCartaDeCreditoSAP>>>>>');

        for (Carta_de_Credito__c carta : cartasDeCredito) {
            IdDocEntryMap.put(carta.Id, carta.DocEntry_SAP__c);
        }

        System.debug('<<<<<IdDocEntryMap>>>>> ' + IdDocEntryMap);

        if(!IdDocEntryMap.isEmpty()) CartaDeCreditoPorObitoUseCase.cancelarCartaDeCreditoSAPAsync(IdDocEntryMap);

    }

    @future(callout=true)
    public static void criarCartaDeCreditoSAPAsync(List<String> cartasDeCreditoIds){

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        CartaDeCreditoRepository cartaCreditoRepo = new CartaDeCreditoRepository();

        try {
            List<Carta_de_Credito__c> cartasParaAtualizar = new List<Carta_de_Credito__c>();

            for (String id : cartasDeCreditoIds) {

                CriarCartaDeCreditoSAPUseCase criarCartaUseCase = new CriarCartaDeCreditoSAPUseCase(id, log, token);
                criarCartaUseCase.executar();
                Carta_de_Credito__c cartaAtualizada = criarCartaUseCase.obterCartaDeCreditoAtualizada();

                cartasParaAtualizar.add(cartaAtualizada);
            }

            if(cartasParaAtualizar.size() > 0) cartaCreditoRepo.atualizar(cartasParaAtualizar);
            
        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
        } finally {
            log.salvar();
        }
        
    }
    @future(callout=true)
    public static void cancelarCartaDeCreditoSAPAsync(Map<String,String> IdDocEntryMap){

        
        System.debug('<<<<<cancelarCartaDeCreditoSAPAsync>>>>> ' + IdDocEntryMap);

        Log log = new Log();
        CartaDeCreditoRepository cartaCreditoRepo = new CartaDeCreditoRepository();

        try {

            CancelarCartaDeCreditoSAPCallout cancelarCartaCallout = new CancelarCartaDeCreditoSAPCallout(log);
            List<Carta_de_Credito__c> cartasParaAtualizar = new List<Carta_de_Credito__c>();
            
            for (String cartaId : IdDocEntryMap.keySet()) {

                Boolean cancelada = cancelarCartaCallout.cancelar(IdDocEntryMap.get(cartaId));

                System.debug('<<<<<IdDocEntryMap.get(cartaId)>>>>> ' + IdDocEntryMap.get(cartaId));
                System.debug('<<<<<cancelada>>>>> ' + cancelada);

                if(cancelada){
                    Carta_de_Credito__c cartaParaAtualizar = new Carta_de_Credito__c(Id = cartaId);
                    cartaParaAtualizar.CanceladoNoSAP__c = true;
                    cartasParaAtualizar.add(cartaParaAtualizar);
                }
            }

            System.debug('<<<<<cartasParaAtualizar>>>>> ' + cartasParaAtualizar);

            if(cartasParaAtualizar.size() > 0) cartaCreditoRepo.atualizar(cartasParaAtualizar);

        } catch (Exception ex) {
            System.debug('ex.getMessage() --> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() --> ' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
        } finally {
            log.salvar();
        }
    }
}