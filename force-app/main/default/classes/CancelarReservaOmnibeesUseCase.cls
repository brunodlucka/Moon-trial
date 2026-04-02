public class CancelarReservaOmnibeesUseCase {

    private static final String MSG_RESERVA_NAO_ENCONTRADA = 'Não foi possível realizar o cancelamento pois não foi encontrada uma reserva com este código.';
    private static final String MSG_ERRO_NO_CANCELAMENTO = 'Ocorreu um erro ao efetuar o cancelamento. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    private IObterReservaOmnibeesCallout obterReservaOmnibeesCallout;
    private ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout;
    private ResgateRepository resgateRepo;
    private CaseRepository caseRepo;
    private AssetRepository assetRepo;
    private Resgate__c resgate;
    private Id resgateId;
    ProtocoloRepository protoRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    AccountRepository accountRepo;
    ContactRepository contactRepo;
    private Boolean semMulta;
    private Decimal valorMultaDeCancelamento;

    Decimal valorPagoComplemento;
    Decimal valorTotalPagoDoComplemento;
    ProductRepository productRepo;
    CartaDeCreditoRepository cartaRepo;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    FaturaVindiCallout faturaVindiCallout;
    ParcelaSAPCallout parcelaSAPCallout;
    Log log;
    TokenSAP tokenSAP;

    List<Asset> ativosDoResgate;

    public CancelarReservaOmnibeesUseCase (
        Log log,
        IObterReservaOmnibeesCallout obterReservaOmnibeesCallout, 
        ICancelarReservaOmnibeesCallout cancelarReservaOmnibeesCallout, 
        Id resgateId,
        Boolean semMulta,
        Decimal valorPagoComplemento
    ) {
        this.log = log;
        this.tokenSAP = new TokenSAP(this.log);
        this.obterReservaOmnibeesCallout = obterReservaOmnibeesCallout;
        this.cancelarReservaOmnibeesCallout = cancelarReservaOmnibeesCallout;
        this.resgateId = resgateId;
        this.semMulta = semMulta;
        this.valorPagoComplemento = valorPagoComplemento;
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
        this.protoRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
        this.productRepo = new ProductRepository();
        this.cartaRepo = new CartaDeCreditoRepository();
        
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.tokenSAP);
        this.ativosDoResgate = new List<Asset>();
    }

    public Resposta executar() {

        this.resgate = this.resgateRepo.obterPorId(this.resgateId);

        if(this.resgate == null) {
            return new ReservaNaoEncontrada();
        }

        ResgateWrapper resgateEncapsulado = new ResgateWrapper(this.resgate);

        if(resgateEncapsulado.obterLegado()) {
            System.debug('LEGADO - Cancelamento Salesforce');
            executarProcessosSalesforce();
            new EmailDeConfirmacaoDeCancelamento(resgateEncapsulado.obterIdDoResgate(), this.resgateRepo).enviar();
            return new Sucesso();
        }
        else {
            try {
            System.debug('Cancelamento Geral');
            IObterReservaOmnibeesResponse obterReservaResponse = this.obterReservaOmnibeesCallout.obter(resgateEncapsulado.obterNumeroDaReserva());

            if(obterReservaResponse.obterDetalhesDaReserva() == null) {
                this.obterReservaOmnibeesCallout.salvarLog();
                return new ReservaNaoEncontrada();
            }

            ParametrosCancelamento parametrosCancelamento = new ParametrosCancelamento (
                obterReservaResponse.obterDetalhesDaReserva(), 
                resgateEncapsulado.obterNumeroDaReserva()
            );

            ICancelarReservaOmnibeesResponse cancelarReservaResponse = this.cancelarReservaOmnibeesCallout.cancelar(parametrosCancelamento);
                this.valorMultaDeCancelamento = cancelarReservaResponse.obterCustoDoCancelamento();

            if(!cancelarReservaResponse.cancelouReservaComSucesso()) {
                    this.cancelarReservaOmnibeesCallout.salvarLog(resgateEncapsulado.obterIdDoResgate());
                return new ErroNoCancelamento();
            }

            Boolean complementoBonificado = verificarComplementoBonificado();

            // se não ocorreu falha no cancelamento, cancela o complemento na Vindi se houver
            if (this.semMulta && String.isNotEmpty(this.resgate.IdVindiComplemento__c)) {
                try {
                    cancelarComplementoNaVindi();
                    calcularValorTotalPagoDeComplemento();
                } catch (Exception ex) {
                    System.debug('Erro no cancelamento do complemento na Vindi');
                    System.debug(ex.getMessage());
                    System.debug(ex.getStackTraceString());
                }
            } else if (complementoBonificado) {
                cancelarInvoiceDoComplementoNoSAP(this.resgate.DocEntryParcelaoComplemento__c);
            }

            insereAtivosResgateCancelado();
            executarProcessosSalesforce();
            new EmailDeConfirmacaoDeCancelamento(resgateEncapsulado.obterIdDoResgate(), this.resgateRepo).enviar();
            } catch (Exception ex) {
                throw ex;
            } finally {
                this.log.setContaId(this.resgate.Conta__c);
                this.log.setResgateId(this.resgate.Id);
                this.log.salvar();
            }
        }

            return new Sucesso();
        }

    private void cancelarComplementoNaVindi() {
        ProdutoAssinaturaVindiCallout.ProductItemResponse response = this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(this.resgate.IdVindiComplemento__c);   
        this.resgate.ComplementoCanceladoVindi__c = response.integrouComSucesso();  
    }

    private void insereAtivosResgateCancelado() {
        this.ativosDoResgate = this.assetRepo.obterPorResgates(new List<String> { this.resgate.Id }, new List<String> { AssetPickListsValues.RESERVADO });
        
        if (this.semMulta) {
            Map<Id, Decimal> mapAssinaturaDiarias = new Map<Id, Decimal>();
            Map<Id, Decimal> mapAssinaturaValor = new Map<Id, Decimal>();
            List<ResgateCancelado__b> listResgateCancelado = new List<ResgateCancelado__b>();

            for (Asset ativo : this.ativosDoResgate) {
                if (mapAssinaturaDiarias.containsKey(ativo.SBQQ__CurrentSubscription__c)) {
                    Decimal qtd = mapAssinaturaDiarias.get(ativo.SBQQ__CurrentSubscription__c) + 1;
                    mapAssinaturaDiarias.put(ativo.SBQQ__CurrentSubscription__c, qtd);
                } else {
                    mapAssinaturaDiarias.put(ativo.SBQQ__CurrentSubscription__c, 1);
                }

                Decimal valorResgate = ativo.Valor_de_resgate__c ?? 0;
                if (mapAssinaturaValor.containsKey(ativo.SBQQ__CurrentSubscription__c)) {
                    Decimal valor = mapAssinaturaValor.get(ativo.SBQQ__CurrentSubscription__c) + valorResgate;
                    mapAssinaturaValor.put(ativo.SBQQ__CurrentSubscription__c, valor);
                } else {
                    mapAssinaturaValor.put(ativo.SBQQ__CurrentSubscription__c, valorResgate);
                }
            }

            for (Id subId : mapAssinaturaDiarias.keySet()) {
                ResgateCancelado__b rc = new ResgateCancelado__b(
                    Resgate__c = this.resgate.Id,
                    Assinatura__c = subId,
                    QuantidadeDiarias__c = mapAssinaturaDiarias.get(subId),
                    ValorResgate__c = mapAssinaturaValor.get(subId)
                );
                listResgateCancelado.add(rc);
            }
    
            if (!listResgateCancelado.isEmpty() && !Test.isRunningTest()) { Database.insertImmediate(listResgateCancelado); }
        }
    }

    private void gerarCartaDeCreditoComplementoPago(Case casoCriado) {
        CartaDeCreditoFactory.Parametros paramCarta = new CartaDeCreditoFactory.Parametros();
        paramCarta.caso = casoCriado;
        paramCarta.credito = this.valorTotalPagoDoComplemento;

        CartaDeCreditoFactory factory = new CartaDeCreditoFactory(paramCarta);
        Carta_de_Credito__c cartaGerada = factory.criarCartaDeCreditoParaComplementoDeReserva();
        this.cartaRepo.cadastrar(cartaGerada);
        
        this.resgate.CartaDeCredito__c = cartaGerada.Id;
    }

    private void executarProcessosSalesforce() {
        Savepoint sp = Database.setSavepoint();
        try {
            criarRegistros();
            atualizarRegistros();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void atualizarRegistros() {
        atualizarAtivos();
        atualizarResgate();

        // integrar carta de crédito no SAP
        if (this.resgate.CartaDeCredito__c != null) {
            ComplementoReservaAsync__e event = new ComplementoReservaAsync__e();
            event.ResgateId__c = this.resgate.Id;
            event.CartaDeCreditoId__c = this.resgate.CartaDeCredito__c;
            EventBus.publish(event);
        } else if (this.resgate.ValorComplemento__c > 0 && this.semMulta) {
            ComplementoReservaAsync__e event = new ComplementoReservaAsync__e();
            event.ResgateId__c = this.resgate.Id;
            event.PossuiComplemento__c = true;
            EventBus.publish(event);
        }
    }

    private void criarRegistros() {
        Account conta = this.accountRepo.obterPorId(this.resgate.Conta__c);
        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);

        Protocolo__c protocolo = criarProtocolo(conta, contato);
        Case casoCriado = criarCaso(conta, contato, protocolo);

        if (this.semMulta && this.valorPagoComplemento != null && this.valorPagoComplemento > 0) {
            gerarCartaDeCreditoComplementoPago(casoCriado);
        }
    }

    private void atualizarResgate() {
        this.resgate.Status__c = ResgatePickListsValues.CANCELADO;
        this.resgate.CancelamentoComMulta__c = !this.semMulta;
        this.resgate.Multa_cancelamento__c = this.valorMultaDeCancelamento;
        this.resgate.DataDoCancelamento__c = Date.today();
        this.resgateRepo.atualizar(this.resgate);
    }

    private void atualizarAtivos() {
        for(Asset ativo : this.ativosDoResgate) {
            if(this.semMulta) {
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                ativo.Data_de_Utilizacao__c = null;
                ativo.Resgate__c = null;
            }
            else {
                ativo.Status = AssetPickListsValues.UTILIZADO;
                ativo.Data_de_Utilizacao__c = Date.today();
            }
        }

        this.assetRepo.atualizar(this.ativosDoResgate);
    }

    private Boolean isCommunity(){return Site.getSiteId() != null;}

    private Protocolo__c criarProtocolo(Account conta, Contact contato) {

        if(isCommunity()) {
            Protocolo__c protocolo = new Protocolo__c();
            protocolo.Origem__c = 'Portal do Cliente';
            protocolo.Conta__c = conta.Id;
            protocolo.Contato__c = contato.Id;
            this.protoRepo.cadastrar(protocolo);
            return protocolo;
        }

        return this.protoRepo.obterUltimoProtocoloCriadoDa(conta);
    }

    private Case criarCaso(Account conta, Contact contato, Protocolo__c protocolo) {
        Administracao_de_Assuntos__c assunto = this.assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA);

        List<Case> casosParaCriar = new List<Case>();

        Case casoCancelamentoReserva = new Case();
        casoCancelamentoReserva.Protocolo__c = protocolo.Id;
        casoCancelamentoReserva.Categoria__c = CasePickListsValues.AUTOMATICO;
        casoCancelamentoReserva.Status = CasePickListsValues.FINALIZADO;
        casoCancelamentoReserva.Assunto__c = assunto?.Id;
        casoCancelamentoReserva.AccountId = conta.Id;
        casoCancelamentoReserva.ContactId = contato.Id;
        casoCancelamentoReserva.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        casoCancelamentoReserva.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
        casoCancelamentoReserva.Resgate__c = this.resgate.Id;

        casosParaCriar.add(casoCancelamentoReserva);

        if(!this.semMulta){
            List<String> ativosFuturos = new List<String>();
            for (Asset ativo : this.ativosDoResgate) {
                if(ativo.AtivoFuturo__c) ativosFuturos.add(ativo.Id);
            }
            if(ativosFuturos.size() > 0){

                Id filaId = new FilaRepository().obterFila('Fila Cobrança', 'Case').QueueId;
                Administracao_de_Assuntos__c assuntoInadimplente = this.assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_DE_RESERVA_INADIMPLENTE);
                String descricao = '[Resgate Id] ' + this.resgate.Id + '[Ativos] ' + String.join(ativosFuturos, ' | ');

                Case casoCancelamentoDeReservaComAtivosFuturos = new Case();
                     casoCancelamentoDeReservaComAtivosFuturos.Status                  = CasePickListsValues.NOVO;
                     casoCancelamentoDeReservaComAtivosFuturos.Origin                  = CasePickListsValues.AUTOMATICO;
                     casoCancelamentoDeReservaComAtivosFuturos.Tipo_de_atendimento__c  = CasePickListsValues.ATIVO;
                     casoCancelamentoDeReservaComAtivosFuturos.Categoria__c            = CasePickListsValues.AUTOMATICO;
                     casoCancelamentoDeReservaComAtivosFuturos.RecordTypeId            = CasoTipoDeRegistro.COBRANCA;
                     casoCancelamentoDeReservaComAtivosFuturos.Assunto__c              = assuntoInadimplente.Id;
                     casoCancelamentoDeReservaComAtivosFuturos.AccountId               = conta.Id;
                     casoCancelamentoDeReservaComAtivosFuturos.ContactId               = contato.Id;
                     casoCancelamentoDeReservaComAtivosFuturos.OwnerId                 = filaId;
                     casoCancelamentoDeReservaComAtivosFuturos.Resgate__c              = this.resgate.Id;
                     casoCancelamentoDeReservaComAtivosFuturos.Protocolo__c            = protocolo.Id;
                     casoCancelamentoDeReservaComAtivosFuturos.Description             = 'Reserva Cancelada (com multa) utilizava ativos de uma Assinatura Futura, é necessário as devidas tratativas: ' + descricao;
                
                casosParaCriar.add(casoCancelamentoDeReservaComAtivosFuturos);
            }
        }

        this.caseRepo.cadastrar(casosParaCriar);

        return casoCancelamentoReserva;
    }

    private void calcularValorTotalPagoDeComplemento() {

        obterValorPagoNaVindi();

        if (this.valorTotalPagoDoComplemento == 0) {
            cancelarInvoiceDoComplementoNoSAP(this.resgate.DocEntryParcelaoComplemento__c);
        }
    }

    private void obterValorPagoNaVindi() {

        this.valorTotalPagoDoComplemento = 0;

        Set<String> statusDaFatura = new Set<String>{'paid', 'pending'};

        FaturaVindiCallout.BillResponse response = this.faturaVindiCallout.consultarPor(this.resgate.Conta__r.Id_Assinatura_Vindi__c);

        for (FaturaVindiCallout.BillExtension bill : response.bills) {

            if (!statusDaFatura.contains(bill.status)) continue;

            for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                if (faturaContemComplementoDoResgate(billItem.product_item.id, this.resgate.IdVindiComplemento__c)) {
                    this.valorTotalPagoDoComplemento += Decimal.valueOf(billItem.amount);
                }
            }
        }
    }

    private Boolean faturaContemComplementoDoResgate(String productItemId, String idVindiComplemento) {
        return productItemId == idVindiComplemento;
    }

    private Boolean verificarComplementoBonificado() {
        return this.resgate.QuantidadeParcelasComplemento__c == 0;
    }

    private void cancelarInvoiceDoComplementoNoSAP(String DocEntry) {
        Integer statusCode = parcelaSAPCallout.cancelar(DocEntry);
    }

    public class EmailDeConfirmacaoDeCancelamento {
        private final String NOME_MODELO_EMAIL_RESERVA = 'ModeloDoEmailDeReserva';

        private Id resgateId;
        private ResgateWrapper reserva;
        private ResgateRepository resgateRepo;
        private StaticResourceRepository staticResourceRepo;

        public EmailDeConfirmacaoDeCancelamento(Id resgateId, ResgateRepository resgateRepo) {
            this.resgateId = resgateId;
            this.resgateRepo = resgateRepo;
            this.staticResourceRepo = new StaticResourceRepository();
        }

        public void enviar() {
            try {
                // buscando o resgate atualizado no repositório
                this.reserva = new ResgateWrapper(this.resgateRepo.obterPorId(this.resgateId));

                Email email = new Email (
                    obterAssuntoDoEmail(),
                    montarCorpo(),
                    new String[] {this.reserva.obterEmailDaConta()},
                    ConfiguracaoEmpresaUtils.obterRemetente(),
                    this.reserva.obterIdDaConta()
                );

                Boolean enviadoComSucesso = email.enviar();
                System.debug('Email de cancelamento enviado com sucesso > ' + enviadoComSucesso);

            } catch (Exception ex) {
                new Log().excecao(ex);
            }
        }

        @TestVisible
        private String montarCorpo() {
            StaticResource modelo = this.staticResourceRepo.obterPeloNome(NOME_MODELO_EMAIL_RESERVA);

            return String.format(modelo.Body.toString(), new List<String> {
                this.reserva.obterPrimeiroNomeDaConta(),
                this.reserva.obterNumeroDaReserva(),
                this.reserva.obterNomeDoHotel(),
                this.reserva.obterCidadeDoHotel(),
                this.reserva.obterEstadoDoHotel(),
                this.reserva.obterStatusDaReservaParaEnvioDeEmail(),
                this.reserva.obterDataDeCheckIn(),
                this.reserva.obterDataDeCheckOut()
            });
        }

        private String obterAssuntoDoEmail() { 
            return String.format(System.label.assuntoEmailReserva, new List<String> {
                this.reserva.obterStatusDaReservaParaEnvioDeEmail(),
                this.reserva.obterNumeroDaReserva()
            });
        }
    }

    public interface IObterReservaOmnibeesCallout {
        IObterReservaOmnibeesResponse obter(String numeroDaReserva);
        void salvarLog();
    }

    public interface IObterReservaOmnibeesResponse {
        IDetalhesDaReserva obterDetalhesDaReserva(); 
    }

    public interface IDetalhesDaReserva {
        Integer obterCodigoDoHotel();
        Datetime obterDataDeCheckIn();
        Datetime obterDataDeCheckOut();
    }

    public interface ICancelarReservaOmnibeesCallout {
        ICancelarReservaOmnibeesResponse cancelar(CancelarReservaOmnibeesCallout.ICancelarReservaOmnibeesParametros parametrosCancelamento);
        void salvarLog(Id resgateId);
    }

    public interface ICancelarReservaOmnibeesResponse {
        Boolean cancelouReservaComSucesso();
        Decimal obterCustoDoCancelamento();
    }

    public class ParametrosCancelamento implements CancelarReservaOmnibeesCallout.ICancelarReservaOmnibeesParametros {
        IDetalhesDaReserva detalhesDaReserva;
        String numeroDaReserva;

        public ParametrosCancelamento(IDetalhesDaReserva detalhesDaReserva, String numeroDaReserva) {
            this.detalhesDaReserva = detalhesDaReserva;
            this.numeroDaReserva = numeroDaReserva;
        }

        public String obterNumeroDaReserva() {
            return this.numeroDaReserva;
        }

        public Integer obterCodigoDoHotel() {
            return this.detalhesDaReserva.obterCodigoDoHotel();
        }

        public Datetime obterDataDeCheckIn() {
            return this.detalhesDaReserva.obterDataDeCheckIn();
        }

        public Datetime obterDataDeCheckOut() {
            return this.detalhesDaReserva.obterDataDeCheckOut();
        }

        public List<String> obterIndexNumbers() {
            return null;
        }
    }

    public abstract class Resposta {
        public Boolean cancelouComSucesso;
        public String descricaoDoErro;
    }

    public class Sucesso extends Resposta {

        public Sucesso() {
            this.cancelouComSucesso = true;
        }
    }

    public class ReservaNaoEncontrada extends Resposta {

        public ReservaNaoEncontrada() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_RESERVA_NAO_ENCONTRADA;
        }
    }

    public class ErroNoCancelamento extends Resposta {

        public ErroNoCancelamento() {
            this.cancelouComSucesso = false;
            this.descricaoDoErro = MSG_ERRO_NO_CANCELAMENTO;
        }
    }
}