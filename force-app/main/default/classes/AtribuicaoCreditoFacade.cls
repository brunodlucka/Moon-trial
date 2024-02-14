public class AtribuicaoCreditoFacade {
    ParametrosAtribuicaoCredito parametro;
    CartaDeCreditoRepository cartaRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateCreditoRepo;
    CaseRepository caseRepo;

    public AtribuicaoCreditoFacade(ParametrosAtribuicaoCredito parametro) {
        this.parametro = parametro;
        this.cartaRepo = new CartaDeCreditoRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateCreditoRepo = new ResgateDeCreditoRepository();
        this.caseRepo = new CaseRepository();
    }

    public void atribuir() {
        Carta_de_Credito__c cartaCredito = criarCartaDeCredito();
        if(cartaCredito.Id != null) {
            Resgate__c resgate = criarResgate(cartaCredito);
            criarResgateDeCredito(cartaCredito, resgate);
        }
    }

    private Carta_de_Credito__c criarCartaDeCredito() {
        CartaDeCreditoFactory.ParametrosCartaDeCredito parametrosCartaCredito = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametrosCartaCredito.caso = this.caseRepo.obterPorId(this.parametro.casoId);
        parametrosCartaCredito.credito = this.parametro.credito;
        parametrosCartaCredito.precoDeListaProduto = this.parametro.precoLista;
        parametrosCartaCredito.novaQntdContratada = this.parametro.quantidade;
        parametrosCartaCredito.ciclosRestantes = this.parametro.ciclosRestantes();

        Carta_de_Credito__c cartaCredito;
        
        if (this.parametro.reducao) {
            cartaCredito = new CartaDeCreditoFactory().criarCartaDeCreditoParaReducaoComValorReconcileAmountCalculado(parametrosCartaCredito);
        } else {
            cartaCredito = new CartaDeCreditoFactory().criarCartaDeCreditoParaUpgradeComValorReconcileAmountCalculado(parametrosCartaCredito);
        }

        if(cartaCredito.Valor_inicial__c != null && cartaCredito.Valor_inicial__c > 0)
            cartaRepo.cadastrar(cartaCredito);

        return cartaCredito;
    }

    private Resgate__c criarResgate(Carta_de_Credito__c cartaCredito) {
        Resgate__c resgate = new ResgateFactory().criarResgate(cartaCredito);
        resgateRepo.cadastrar(resgate);
        return resgate;
    }

    private void criarResgateDeCredito(Carta_de_Credito__c cartaCredito,Resgate__c resgate) {
        ResgateDeCreditoFactory.ParametrosResgateCredito parametrosResgate = new ResgateDeCreditoFactory.ParametrosResgateCredito();
        parametrosResgate.cartaCredito = cartaCredito;
        parametrosResgate.resgate = resgate;
        parametrosResgate.precoDeListaProduto = this.parametro.precoLista;
        parametrosResgate.novaQntdContratada = this.parametro.quantidade;
        parametrosResgate.cicloAtual = this.parametro.cicloAtual;
        parametrosResgate.totalCiclos = this.parametro.totalCiclos;

        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCredito(parametrosResgate);
        resgateCreditoRepo.cadastrar(resgateCredito);
    }

    public class ParametrosAtribuicaoCredito {
        public Decimal precoLista {get;set;}
        public Decimal credito {get;set;}
        public Integer quantidade {get;set;}
        public Integer cicloAtual {get;set;}
        public Integer totalCiclos {get;set;}
        public String casoId {get;set;}
        public Boolean reducao {get;set;}

        public Integer ciclosRestantes() {
            return this.totalCiclos - this.cicloAtual;
        }
    }
}