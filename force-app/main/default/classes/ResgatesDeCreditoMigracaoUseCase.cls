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

        try {
            carregarMapCartasDeCredito();
            carregarMapItemCarta();
            carregarMapResgatesDeCredito();
            vincularRegistros();

            if(this.itensParaAtualizar.size() > 0) update this.itensParaAtualizar;
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
        
    }

    public void vincularRegistros(){

        List<Item_de_manutencao__c> itensPendentesDeCarta = new List<Item_de_manutencao__c>();
        Map<String, Carta_de_Credito__c> itemCartaSemResgate = new Map<String, Carta_de_Credito__c>();
        List<SObject> registrosParaCriar = new List<SObject>();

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

        if(itensPendentesDeCarta.size() > 0){
            for (Item_de_manutencao__c item : itensPendentesDeCarta) {

                if(item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA){

                    Item_de_manutencao__c itemMultaNaoCompensatoria = obterItemMultaNaoCompensatoria(item.IdVindi__c);

                    if(itemMultaNaoCompensatoria == null) continue;

                    String cartaId = this.itemCartaMap.get(item.Id).Id;

                    alimentarRegistrosParaCriar(registrosParaCriar, item.Conta__c, cartaId, itemMultaNaoCompensatoria.Id, null, item.Id);
                    alimentarItensParaAtualizar(item.Id, cartaId);

                }

                if(item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE){

                    String idLinha = item.Assinatura__r.SBQQ__OriginalQuoteLine__c;

                    if(idLinha == null) continue;

                    String cartaId = this.itemCartaMap.get(item.Id).Id;

                    alimentarRegistrosParaCriar(registrosParaCriar, item.Conta__c, cartaId, null, idLinha, item.Id);
                    alimentarItensParaAtualizar(item.Id, cartaId);
                }
            }
        }

        if(registrosParaCriar.size() > 0) insert registrosParaCriar;

    }

    public void alimentarRegistrosParaCriar(List<SObject> registrosParaCriar, String contaId, String cartaId, String itemId, String linhaId, String itemAbatimento){

        Resgate__c resgateParaCriar = new Resgate__c();
                   resgateParaCriar.Conta__c = contaId;
                   resgateParaCriar.CartaDeCredito__c = cartaId;
                   resgateParaCriar.RecordTypeId = ResgateTipoDeRegistro.CONSUMO_CREDITO;
        
        registrosParaCriar.add(resgateParaCriar);

        Resgate_de_Credito__c resgateDeCreditoParaCriar = new Resgate_de_Credito__c();
                              resgateDeCreditoParaCriar.Conta__c = contaId;
                              resgateDeCreditoParaCriar.Carta_de_credito__c = cartaId;
                              resgateDeCreditoParaCriar.Resgate__c = resgateParaCriar.Id;
                              resgateDeCreditoParaCriar.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
                              resgateDeCreditoParaCriar.ItemDeManutencaoAbatimento__c = itemAbatimento;

        if(itemId != null){
            resgateDeCreditoParaCriar.ItemDeManutencao__c = itemId;
        }else {
            resgateDeCreditoParaCriar.QuoteLine__c = linhaId;
        }
            
        registrosParaCriar.add(resgateDeCreditoParaCriar);
    }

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
            if(this.contaCartasDeCreditoMap.containsKey(item.Conta__c)){

                for (Carta_de_Credito__c carta : this.contaCartasDeCreditoMap.get(item.Conta__c)) {

                    Decimal saldo = carta.Valor_inicial__c - carta.Valor_resgatado__c;

                    if(carta.CreatedDate <= item.DataCriacaoVindi__c && item.ValorTotal__c <= saldo){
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

        List<Carta_de_Credito__c> cartasDeCredito = [SELECT Id, CreatedDate, Conta__c, Valor_inicial__c, Valor_resgatado__c FROM Carta_de_Credito__c WHERE Conta__c IN : contaIds ORDER BY CreatedDate];

        for (Carta_de_Credito__c carta : cartasDeCredito) {
            if(this.contaCartasDeCreditoMap.containsKey(carta.Conta__c)){
                this.contaCartasDeCreditoMap.get(carta.Conta__c).add(carta);
            }else {
                this.contaCartasDeCreditoMap.put(carta.Conta__c, new List<Carta_de_Credito__c>{carta});
            }
        }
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