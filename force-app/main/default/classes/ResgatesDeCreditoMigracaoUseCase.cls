public class ResgatesDeCreditoMigracaoUseCase {

    public List<Item_de_manutencao__c> itens;
    public Map<String, List<Carta_de_Credito__c>> contaCartasDeCreditoMap;
    public Map<String, Carta_de_Credito__c> itemCartaMap;
    public Map<String, Resgate__c> resgatesDeCreditoMap;

    public List<String> cartasIds;

    public List<Item_de_manutencao__c> itensParaAtualizar;
    public List<Resgate__c> resgatesParaCriar;

    public ResgatesDeCreditoMigracaoUseCase(List<Item_de_manutencao__c> itens) {
        this.itens = itens;
        this.contaCartasDeCreditoMap = new Map<String, List<Carta_de_Credito__c>>();
        this.itemCartaMap = new Map<String, Carta_de_Credito__c>();
        this.resgatesDeCreditoMap = new Map<String, Resgate__c>();

        this.cartasIds = new List<String>(); // Lista auxiliar para facilitar no select de resgates.

        this.itensParaAtualizar = new List<Item_de_manutencao__c>();
        this.resgatesParaCriar = new List<Resgate__c>();
    }

    public void executar(){

        System.debug('Itens vindo do batch size::: ' + this.itens.size());

        try {
            carregarMapCartasDeCredito();
            carregarMapItemCarta();
            carregarMapResgatesDeCredito();
            vincularRegistros();

            System.debug('Itens para atualizar Size::: ' + itensParaAtualizar.size());

            if(this.itensParaAtualizar.size() > 0) update this.itensParaAtualizar;
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
        
    }

    public void vincularRegistros(){

        List<Item_de_manutencao__c> itensPendentesDeCarta = new List<Item_de_manutencao__c>();
        Map<String, Carta_de_Credito__c> itemCartaSemResgate = new Map<String, Carta_de_Credito__c>();
        List<SObject> registrosParaCriar = new List<SObject>();

        // List<Resgate__c> resgatesParaCriar = new List<Resgate__c>();

        Map<String, Resgate__c> resgatesAbatimentoMultaMap = new Map<String, Resgate__c>();
        Map<String, Resgate__c> resgatesAbatimentoMensalidadeMap = new Map<String, Resgate__c>();

        List<Resgate_de_Credito__c> resgatesDeCreditoAbatimentoMultaParaCriar = new List<Resgate_de_Credito__c>();
        List<Resgate_de_Credito__c> resgatesDeCreditoAbatimentoMensalidadeParaCriar = new List<Resgate_de_Credito__c>();


        for (Item_de_manutencao__c item : this.itens) {

            if(this.itemCartaMap.containsKey(item.Id)){

                String cartaId = this.itemCartaMap.get(item.Id).Id;

                if(this.resgatesDeCreditoMap.containsKey(cartaId)){

                    alimentarItensParaAtualizar(item.Id, cartaId);

                }else {
                    itensPendentesDeCarta.add(item);
                    itemCartaSemResgate.put(item.Id, this.itemCartaMap.get(item.Id));
                }
            }
        }

        System.debug('Itens Pendentes de Carta Size::: ' + itensPendentesDeCarta.size());

        if(itensPendentesDeCarta.size() > 0){
            for (Item_de_manutencao__c item : itensPendentesDeCarta) {

                if (this.itemCartaMap.get(item.Id).Status__c != CartaDeCreditoPickListsValues.VALIDA) {
                        continue;
                }

                if(item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA){

                    Item_de_manutencao__c itemMultaNaoCompensatoria = obterItemMultaNaoCompensatoria(item.IdVindi__c);

                    if(itemMultaNaoCompensatoria == null) continue;

                    String cartaId = this.itemCartaMap.get(item.Id).Id;

                    // alimentarRegistrosParaCriar(registrosParaCriar, item.Conta__c, cartaId, itemMultaNaoCompensatoria.Id, null, item.Id);
                    criarResgates(resgatesAbatimentoMultaMap, item.Conta__c, cartaId);
                    criarResgatesDeCredito(resgatesDeCreditoAbatimentoMultaParaCriar, item.Conta__c, cartaId, itemMultaNaoCompensatoria.Id, null, item.Id);
                    alimentarItensParaAtualizar(item.Id, cartaId);

                }

                if(item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE){

                    String idLinha = item.Assinatura__r.SBQQ__OriginalQuoteLine__c;

                    if(idLinha == null) continue;

                    String cartaId = this.itemCartaMap.get(item.Id).Id;

                    // alimentarRegistrosParaCriar(registrosParaCriar, item.Conta__c, cartaId, null, idLinha, item.Id);
                    criarResgates(resgatesAbatimentoMensalidadeMap, item.Conta__c, cartaId);
                    criarResgatesDeCredito(resgatesDeCreditoAbatimentoMensalidadeParaCriar, item.Conta__c, cartaId, null, idLinha, item.Id);
                    alimentarItensParaAtualizar(item.Id, cartaId);
                }
            }
        }

        System.debug('resgatesAbatimentoMultaMap Size::: ' + resgatesAbatimentoMultaMap.size());

        // if(registrosParaCriar.size() > 0) insert registrosParaCriar;
        if (resgatesAbatimentoMultaMap.size() > 0) {
            insert resgatesAbatimentoMultaMap.values();
        }

        System.debug('resgatesAbatimentoMensalidadeMap Size::: ' + resgatesAbatimentoMensalidadeMap.size());

        if (resgatesAbatimentoMensalidadeMap.size() > 0) {
            insert resgatesAbatimentoMensalidadeMap.values();
        }

        System.debug('resgatesDeCreditoAbatimentoMultaParaCriar Size::: ' + resgatesDeCreditoAbatimentoMultaParaCriar.size());

        if (!resgatesDeCreditoAbatimentoMultaParaCriar.isEmpty()) {
            for (Resgate_de_Credito__c resgateDeCreditoMulta : resgatesDeCreditoAbatimentoMultaParaCriar) {
                resgateDeCreditoMulta.Resgate__c = resgatesAbatimentoMultaMap.get(resgateDeCreditoMulta.Conta__c).Id;
            }

            insert resgatesDeCreditoAbatimentoMultaParaCriar;
        }

        System.debug('resgatesDeCreditoAbatimentoMensalidadeParaCriar Size::: ' + resgatesDeCreditoAbatimentoMensalidadeParaCriar.size());

        if (!resgatesDeCreditoAbatimentoMensalidadeParaCriar.isEmpty()) {
            for (Resgate_de_Credito__c resgateDeCreditoMensalidade : resgatesDeCreditoAbatimentoMensalidadeParaCriar) {
                resgateDeCreditoMensalidade.Resgate__c = resgatesAbatimentoMensalidadeMap.get(resgateDeCreditoMensalidade.Conta__c).Id;
            }

            insert resgatesDeCreditoAbatimentoMensalidadeParaCriar;            
        }
    }

    public void criarResgates(
        Map<String, Resgate__c> resgatesParaCriarPorContaMap, 
        String contaId, 
        String cartaId
    ) {
        Resgate__c resgateParaCriar = new Resgate__c();
                   resgateParaCriar.Conta__c = contaId;
                   resgateParaCriar.CartaDeCredito__c = cartaId;
                   resgateParaCriar.RecordTypeId = ResgateTipoDeRegistro.CONSUMO_CREDITO;
        
        // resgatesParaCriar.add(resgateParaCriar);
        resgatesParaCriarPorContaMap.put(contaId, resgateParaCriar);
    }

    public void criarResgatesDeCredito(
        List<Resgate_de_Credito__c> resgatesDeCreditoParaCriar, 
        String contaId, 
        String cartaId, 
        String itemId, 
        String linhaId, 
        String itemAbatimento
    ) {
        Resgate_de_Credito__c resgateDeCreditoParaCriar = new Resgate_de_Credito__c();
                              resgateDeCreditoParaCriar.Conta__c = contaId;
                              resgateDeCreditoParaCriar.Carta_de_credito__c = cartaId;
                            //   resgateDeCreditoParaCriar.Resgate__c = resgateParaCriar.Id;
                              resgateDeCreditoParaCriar.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
                              resgateDeCreditoParaCriar.ItemDeManutencaoAbatimento__c = itemAbatimento;

        if(itemId != null){
            resgateDeCreditoParaCriar.ItemDeManutencao__c = itemId;
        }else {
            resgateDeCreditoParaCriar.QuoteLine__c = linhaId;
        }
            
        resgatesDeCreditoParaCriar.add(resgateDeCreditoParaCriar);
    }

    // public void alimentarRegistrosParaCriar(List<SObject> registrosParaCriar, String contaId, String cartaId, String itemId, String linhaId, String itemAbatimento){

    //     Resgate__c resgateParaCriar = new Resgate__c();
    //                resgateParaCriar.Conta__c = contaId;
    //                resgateParaCriar.CartaDeCredito__c = cartaId;
    //                resgateParaCriar.RecordTypeId = ResgateTipoDeRegistro.CONSUMO_CREDITO;
        
    //     registrosParaCriar.add(resgateParaCriar);

    //     Resgate_de_Credito__c resgateDeCreditoParaCriar = new Resgate_de_Credito__c();
    //                           resgateDeCreditoParaCriar.Conta__c = contaId;
    //                           resgateDeCreditoParaCriar.Carta_de_credito__c = cartaId;
    //                           resgateDeCreditoParaCriar.Resgate__c = resgateParaCriar.Id;
    //                           resgateDeCreditoParaCriar.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
    //                           resgateDeCreditoParaCriar.ItemDeManutencaoAbatimento__c = itemAbatimento;

    //     if(itemId != null){
    //         resgateDeCreditoParaCriar.ItemDeManutencao__c = itemId;
    //     }else {
    //         resgateDeCreditoParaCriar.QuoteLine__c = linhaId;
    //     }
            
    //     registrosParaCriar.add(resgateDeCreditoParaCriar);
    // }

    public void carregarMapResgatesDeCredito(){

        if(!this.cartasIds.isEmpty()){
            List<Resgate__c> resgates = [SELECT Id, CartaDeCredito__c FROM Resgate__c WHERE CartaDeCredito__c IN: this.cartasIds AND RecordTypeId = :ResgateTipoDeRegistro.CONSUMO_CREDITO];

            for (Resgate__c resgate : resgates) {
                this.resgatesDeCreditoMap.put(resgate.CartaDeCredito__c, resgate);
            }
        }
    }

    public void carregarMapItemCarta(){
        for (Item_de_manutencao__c item : this.itens) {
            System.debug('Item::: ' + item + ' / Conta::: ' + item.Conta__c);
            if(this.contaCartasDeCreditoMap.containsKey(item.Conta__c)){
                System.debug('Contem conta no map');

                for (Carta_de_Credito__c carta : this.contaCartasDeCreditoMap.get(item.Conta__c)) {

                    System.debug('Carta::: ' + carta);

                    Decimal saldo = carta.Valor_inicial__c - carta.Valor_resgatado__c;

                    System.debug('Carta Created Date::: ' + carta.CreatedDate + ' / Item Data Criação Vindi::: ' + item.DataCriacaoVindi__c);
                    System.debug('Saldo::: ' + saldo + ' / Item Valor Total::: ' + item.ValorTotal__c);

                    if(item.DataCriacaoVindi__c != null && item.ValorTotal__c <= saldo){
                        this.itemCartaMap.put(item.Id, carta);
                        this.cartasIds.add(carta.Id);
                        break;
                    }
                }
            }
        }
    }

    public void carregarMapCartasDeCredito(){

        Set<String> contaIds = new Set<String>();

        for (Item_de_manutencao__c item : this.itens) {
            contaIds.add(item.Conta__c);
        }

        List<Carta_de_Credito__c> cartasDeCredito = [SELECT Id, CreatedDate, Conta__c, Valor_inicial__c, Valor_resgatado__c, Status__c FROM Carta_de_Credito__c WHERE Conta__c IN : contaIds ORDER BY CreatedDate];
        System.debug('Cartas de crédito size::: ' + cartasDeCredito.size());

        for (Carta_de_Credito__c carta : cartasDeCredito) {
            if(this.contaCartasDeCreditoMap.containsKey(carta.Conta__c)){
                this.contaCartasDeCreditoMap.get(carta.Conta__c).add(carta);
            }else {
                this.contaCartasDeCreditoMap.put(carta.Conta__c, new List<Carta_de_Credito__c>{carta});
            }
        }

        System.debug('contaCartasDeCreditoMap Size::: ' + contaCartasDeCreditoMap.size());
    }

    public Item_de_manutencao__c obterItemMultaNaoCompensatoria(String vindiId){
        List<DescontoProdutoAssinaturaVindiBO__b> descontoBO = [SELECT Id, ProductItemId__c FROM DescontoProdutoAssinaturaVindiBO__b WHERE DiscountId__c = :vindiId AND ProcessadoNoSF__c = 'TRUE'];

        if(!descontoBO.isEmpty()){

            String productItemId = descontoBO[0].ProductItemId__c;

            List<Item_de_manutencao__c> itemMultaNaoCompensatoria = [SELECT Id FROM Item_de_manutencao__c WHERE RecordTypeId = :ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA AND IdVindi__c = :productItemId];

            if(!itemMultaNaoCompensatoria.isEmpty()) return itemMultaNaoCompensatoria[0];
        }

        return null;
    }

    public void alimentarItensParaAtualizar(String itemId, String cartaId){

        Item_de_manutencao__c itemParaAtualizar = new Item_de_manutencao__c();
                              itemParaAtualizar.Id = itemId;
                              itemParaAtualizar.CartaDeCredito__c = cartaId;

        this.itensParaAtualizar.add(itemParaAtualizar);
    }
}