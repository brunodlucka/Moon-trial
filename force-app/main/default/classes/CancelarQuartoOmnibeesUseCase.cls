/**
 * UseCase utilizada para realizar o cancelamento de quarto de uma reserva na Omnibees.
 * Autor: Leonardo Barão
 * Data: 24/07/2023
 */
public class CancelarQuartoOmnibeesUseCase {
    Log log;
    List<Item_de_resgate__c> itensDeResgate;
    Boolean cancelouResgate;

    ItemdeResgateRepository itemDeResgateRepo;
    ProtocoloRepository protoRepo;
    ContactRepository contatoRepo;
    CaseRepository casoRepo;
    AdministracaodeAssuntosRepository admAssuntoRepo;
    ResgateRepository resgateRepo;
    AssetRepository assetRepo;
    CartaDeCreditoRepository cartaRepo;

    Decimal valorCartaDeCredito;
    Case casoCriado;

    CancelarReservaOmnibeesCallout cancelarReservaCallout;

    public CancelarQuartoOmnibeesUseCase(List<String> itemDeResgateIds) {
        this.log = new Log();
        this.cancelarReservaCallout = new CancelarReservaOmnibeesCallout(this.log);
        this.itemDeResgateRepo = new ItemDeResgateRepository();
        this.protoRepo = new ProtocoloRepository();
        this.contatoRepo = new ContactRepository();
        this.casoRepo = new CaseRepository();
        this.admAssuntoRepo = new AdministracaodeAssuntosRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
        this.cartaRepo = new CartaDeCreditoRepository();

        this.itensDeResgate = this.itemDeResgateRepo.obterItensDeResgatePorIds(itemDeResgateIds);
        this.cancelouResgate = false;
        this.valorCartaDeCredito = 0;
        this.casoCriado = new Case();
    }

    public Boolean executar() {
        Boolean sucesso;

        try {
            realizarOperacoesCancelamentoDeQuarto();
            sucesso = true;
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
            sucesso = false;
        } finally {
            this.log.setContaId(obterIdDaConta());
            this.log.setResgateId(obterIdDoResgate());
            this.log.salvar();
        }

        return sucesso;
    }

    private void realizarOperacoesCancelamentoDeQuarto() {
        Boolean retornoOmnibees = efetuaCancelamentoQuartoOmnibees();

        if (!retornoOmnibees) { throw new GenericException('Ocorreu uma falha no cancelamento do quarto na Omnibees'); }

        realizarOperacoesSalesForce();

        if (this.cancelouResgate) {
            enviarEmailDeCancelamento();
        }
    }

    private Boolean efetuaCancelamentoQuartoOmnibees() {
        CancelarReservaOmnibeesCallout.SendHotelResCancelResponse response = this.cancelarReservaCallout.cancelar(obterParametrosProcesso());
        return response.cancelouReservaComSucesso();
    }

    private void realizarOperacoesSalesForce() {
        Savepoint sp = Database.setSavepoint();

        try {
            criarRegistros();
            atualizarRegistros();
        } catch (Exception ex) {
            this.cancelouResgate = false;
            Database.rollback(sp);
            throw ex;
        }
    }

    private void criarRegistros() {
        Id contatoId = this.contatoRepo.obterContatoPrincipalDa(obterIdDaConta())?.Id;

        Protocolo__c protocolo = criarProtocolo(obterIdDaConta(), contatoId);
        criarCaso(protocolo);
    }

    private void atualizarRegistros() {
        atualizarItensDeResgate();
        atualizarResgate();
    }

    private Protocolo__c criarProtocolo(Id contaId, Id contatoId) {
        if (isCommunity()) {
            Protocolo__c protocolo = new Protocolo__c();
            protocolo.Origem__c = 'Portal do Cliente';
            protocolo.Conta__c = contaId;
            protocolo.Contato__c = contatoId;
            this.protoRepo.cadastrar(protocolo);
            return protocolo;
        }

        return this.protoRepo.obterUltimoProtocoloCriadoDa(new Account(Id = contaId));
    }

    private void criarCaso(Protocolo__c protocolo) {
        Administracao_de_Assuntos__c assunto = this.admAssuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_QUARTO);

        Case casoCancelamento = new Case();
        casoCancelamento.Assunto__c = assunto?.Id;
        casoCancelamento.RecordTypeId = CasoTipoDeRegistro.GERAL;
        casoCancelamento.Protocolo__c = protocolo.Id;
        casoCancelamento.AccountId = protocolo.Conta__c;
        casoCancelamento.ContactId = protocolo.Contato__c;
        casoCancelamento.Origin = CasePickListsValues.PORTAL_CLIENTE;
        casoCancelamento.Status = CasePickListsValues.FINALIZADO;
        casoCancelamento.Resgate__c = obterIdDoResgate();

        this.casoRepo.cadastrar(casoCancelamento);

        this.casoCriado = casoCancelamento;
    }

    private void atualizarItensDeResgate() {
        List<Item_de_resgate__c> itens = new List<Item_de_resgate__c>();

        for (Item_de_resgate__c item : this.itensDeResgate) {
            itens.add(new Item_de_resgate__c(Id = item.Id, Status__c = ItemDeResgatePickListsValues.STATUS_CANCELADO));
        }

        this.itemDeResgateRepo.atualizar(itens);
    }

    private void atualizarResgate() {
        Resgate__c resgate = this.resgateRepo.obterPorId(obterIdDoResgate());

        // atualiza o Valor total da reserva descontando o valor dos itens de resgate que foram cancelados
        for (Item_de_resgate__c item : this.itensDeResgate) {
            resgate.Valor__c -= item.Valor__c != null ? item.Valor__c : 0;
        }        

        // se não tiver nenhum quarto confirmado depois de cancelar os itens de resgate, cancela o Resgate.
        if (resgate.Quartos_confirmados__c == 0) {
            this.cancelouResgate = true;
            resgate.Status__c = ResgatePickListsValues.CANCELADO;
        }

        atualizarAtivos(resgate);

        if(this.valorCartaDeCredito > 0) gerarCartaDeCreditoComplementoExcedente(this.casoCriado, resgate);

        this.resgateRepo.atualizar(resgate);
    }

    private void atualizarAtivos(Resgate__c resgate) {

        Decimal valorResgateAtualizado = resgate.Valor__c;

        List<Asset> ativos = this.assetRepo.obterPorResgates(new List<String> { obterIdDoResgate() }, new List<String> { AssetPickListsValues.RESERVADO });

        if(this.cancelouResgate){
            for (Asset ativo : ativos) {
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                ativo.Data_de_Utilizacao__c = null;
                ativo.Resgate__c = null;
            }
        }else {
            Decimal valorParaCobrirResgate = 0;
            for (Asset ativo : ativos) {

                if(valorParaCobrirResgate < valorResgateAtualizado){

                    valorParaCobrirResgate += ativo.Product2.Valor_Maximo__c;

                }else {
                    ativo.Status = AssetPickListsValues.DISPONIVEL;
                    ativo.Data_de_Utilizacao__c = null;
                    ativo.Resgate__c = null;
                }
            }

            if(resgate.ValorComplemento__c != null && resgate.ValorComplemento__c > 0){
                if(valorParaCobrirResgate < valorResgateAtualizado){
                    Decimal margemPercentual = ((resgate.ValorComplemento__c - resgate.ValorComplementoSemMargem__c) / resgate.ValorComplemento__c);

                    Decimal valorFaltante = valorResgateAtualizado - valorParaCobrirResgate;

                    Decimal valorOriginalComplemento = resgate.ValorComplemento__c;

                    if(resgate.ValorComplementoSemMargem__c > valorFaltante){
                        valorParaCobrirResgate += valorFaltante;
                        resgate.ValorComplementoSemMargem__c = valorFaltante;
                        resgate.ValorComplemento__c = resgate.ValorComplementoSemMargem__c * (1 + margemPercentual);

                        if(resgate.QuantidadeParcelasComplemento__c != null && resgate.QuantidadeParcelasComplemento__c > 0){
                            this.valorCartaDeCredito = valorOriginalComplemento - resgate.ValorComplemento__c;
                        }                        
                    }
                }else {
                    if(resgate.QuantidadeParcelasComplemento__c != null && resgate.QuantidadeParcelasComplemento__c > 0) this.valorCartaDeCredito = resgate.ValorComplemento__c;
                    resgate.ValorComplementoSemMargem__c = 0;
                    resgate.ValorComplemento__c = 0;
                    resgate.QuantidadeParcelasComplemento__c = 0;
                }
            }
        }


        this.assetRepo.atualizar(ativos);
    }

    private void gerarCartaDeCreditoComplementoExcedente(Case casoCriado, Resgate__c resgate) {
        CartaDeCreditoFactory.Parametros paramCarta = new CartaDeCreditoFactory.Parametros();
        paramCarta.caso = casoCriado;
        paramCarta.credito = this.valorCartaDeCredito;

        CartaDeCreditoFactory factory = new CartaDeCreditoFactory(paramCarta);
        Carta_de_Credito__c cartaGerada = factory.criarCartaDeCreditoParaComplementoDeReserva();
        this.cartaRepo.cadastrar(cartaGerada);
        
        resgate.CartaDeCredito__c = cartaGerada.Id;
    }

    private void enviarEmailDeCancelamento() {
        new CancelarReservaOmnibeesUseCase.EmailDeConfirmacaoDeCancelamento(obterIdDoResgate(), this.resgateRepo).enviar();
    }

    private ParametrosProcesso obterParametrosProcesso() {
        ParametrosProcesso parametros = new ParametrosProcesso();

        parametros.definirCodigoHotel(obterItemDeResgateDefault().Resgate__r.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c);
        parametros.definirNumeroReserva(obterItemDeResgateDefault().Resgate__r.Numero_da_reserva__c);
        parametros.definirDataCheckIn(obterItemDeResgateDefault().Resgate__r.Check_in__c);
        parametros.definirDataCheckOut(obterItemDeResgateDefault().Resgate__r.Check_out__c);

        for (Item_de_resgate__c item : this.itensDeResgate) {
            parametros.adicionarIndexNumber(item.IndexNumber__c);
        }

        return parametros;
    }

    // item default utilizado para fornecer informações do resgate
    private Item_de_resgate__c obterItemDeResgateDefault() {
        return this.itensDeResgate != null ? this.itensDeResgate[0] : null;
    }

    private Id obterIdDaConta() {
        return obterItemDeResgateDefault() != null ? obterItemDeResgateDefault().Resgate__r.Conta__c : null;
    }

    private Id obterIdDoResgate() {
        return obterItemDeResgateDefault() != null ? obterItemDeResgateDefault().Resgate__c : null;
    }

    private Boolean isCommunity() {
        return Site.getSiteId() != null;
    }

    public class ParametrosProcesso implements CancelarReservaOmnibeesCallout.ICancelarReservaOmnibeesParametros {
        private Integer codigoHotel;
        private String numeroReserva;
        private Datetime checkIn;
        private Datetime checkOut;
        private List<String> indexNumbers = new List<String>();

        public Integer obterCodigoDoHotel() {
            return this.codigoHotel;
        }

        public String obterNumeroDaReserva() {
            return this.numeroReserva;
        }

        public Datetime obterDataDeCheckIn() {
            return this.checkIn;
        }

        public Datetime obterDataDeCheckOut() {
            return this.checkOut;
        }

        public List<String> obterIndexNumbers() {
            return this.indexNumbers;
        }

        public void definirCodigoHotel(String codigoHotel) {
            this.codigoHotel = Integer.valueOf(codigoHotel);
        }

        public void definirNumeroReserva(String numeroReserva) {
            this.numeroReserva = numeroReserva;
        }

        public void definirDataCheckIn(Datetime checkIn) {
            this.checkIn = checkIn;
        }

        public void definirDataCheckOut(Datetime checkOut) {
            this.checkOut = checkOut;
        }

        public void adicionarIndexNumber(String indexNumber) {
            this.indexNumbers.add(indexNumber);
        }
    }
}