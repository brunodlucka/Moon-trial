public class AtribuicaoCreditoFacade {
    Parametros parametro;
    
    ResgateDeCreditoFactory.Parametros parametrosResgateCred;

    Case casoRelacionado;
    Carta_de_Credito__c cartaCredito;
    Resgate__c resgateVindi;
    Resgate_de_Credito__c resgateDeCredito;

    CartaDeCreditoRepository cartaRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateCreditoRepo;

    public AtribuicaoCreditoFacade(Parametros parametro) {
        if (parametro.credito == null || parametro.credito == 0) { throw new GenericException('É obrigatório ter um valor de crédito para realizar atribuições'); }
        if (String.isEmpty(parametro.casoId)) { throw new GenericException('É obrigatório ter um ID de caso relacionado'); }

        this.parametro = parametro;
        this.cartaRepo = new CartaDeCreditoRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateCreditoRepo = new ResgateDeCreditoRepository();
        
        this.casoRelacionado = new CaseRepository().obterPorId(this.parametro.casoId);
    }

    public void atribuir() {
        criarCartaDeCredito();
        criarResgates();
    }

    private void criarCartaDeCredito() {
        CartaDeCreditoFactory.Parametros parametrosCarta = gerarParametrosCriarCarta();

        if (this.parametro.reducao) {
            this.cartaCredito = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoParaReducao();
            this.cartaCredito.ReconcileAmount_SAP__c = this.parametro.valorAbatimentoFaturas + this.parametro.valorDescontoMensalidade;
        } else {
            parametrosCarta.precoDeListaProduto = this.parametro.precoLista;
            parametrosCarta.ciclosRestantes = this.parametro.ciclosRestantes;
            parametrosCarta.novaQntdContratada = this.parametro.quantidade;
            this.cartaCredito = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoParaUpgradeDowngrade();
        }

        this.cartaRepo.cadastrar(this.cartaCredito);

        if (this.cartaCredito.Id == null) { throw new GenericException('Falha na criação da carta de crédito'); }
    }

    private void criarResgates() {
        if (this.parametro.reducao) { // Redução de diárias
            if (this.parametro.valorDescontoMensalidade > 0) {
                criarResgateDeCredito(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, this.parametro.valorDescontoMensalidade);
            }

            if (this.parametro.valorAbatimentoFaturas > 0) {
                criarResgateDeCredito(ResgateTipoDeRegistro.ABATIMENTO_FATURAS, this.parametro.valorAbatimentoFaturas);
            }
        } else { // Upgrade e Downgrade
            criarResgateDeCredito(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, null);
        }
    }

    private void criarResgateDeCredito(Id tipoDeRegistroId, Decimal valorResgatado) {
        this.resgateVindi = new ResgateFactory().criarResgate(this.cartaCredito, tipoDeRegistroId);
        this.resgateRepo.cadastrar(this.resgateVindi);

        ResgateDeCreditoFactory.Parametros parametrosResgateCred = gerarParametrosCriarResgateDeCredito();
        if (valorResgatado != null) {
            parametrosResgateCred.valorResgatado = valorResgatado;    
        } else {
            parametrosResgateCred.precoDeListaProduto = this.parametro.precoLista;
            parametrosResgateCred.novaQntdContratada = this.parametro.quantidade;
            parametrosResgateCred.ciclosRestantes = this.parametro.ciclosRestantes;
        }

        this.resgateDeCredito = new ResgateDeCreditoFactory(parametrosResgateCred).criarResgateDeCredito();
        this.resgateCreditoRepo.cadastrar(this.resgateDeCredito);
    }

    private CartaDeCreditoFactory.Parametros gerarParametrosCriarCarta() {
        CartaDeCreditoFactory.Parametros parametrosCarta = new CartaDeCreditoFactory.Parametros();
        parametrosCarta.caso = this.casoRelacionado;
        parametrosCarta.credito = this.parametro.credito;
        return parametrosCarta;
    }

    private ResgateDeCreditoFactory.Parametros gerarParametrosCriarResgateDeCredito() {
        ResgateDeCreditoFactory.Parametros parametrosResgateCred = new ResgateDeCreditoFactory.Parametros();
        parametrosResgateCred.cartaCredito = this.cartaCredito;
        parametrosResgateCred.resgate = this.resgateVindi;
        return parametrosResgateCred;
    }

    public class Parametros {
        public Decimal precoLista {get;set;}
        public Decimal credito {get;set;}
        public Integer quantidade {get;set;}
        public Integer ciclosRestantes {get;set;}
        public String casoId {get;set;}

        // campos exclusivos de redução de diárias
        public Boolean reducao {get;set;}        
        public Decimal valorAbatimentoFaturas {get;set;}
        public Decimal valorDescontoMensalidade {get;set;}
    }
}