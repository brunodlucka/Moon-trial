/**
 * UseCase utilizada para realizar chamada na API /CreditNotes no SAP.
 * Ela é utilizada para 2 cenários:
 *  1 - Para criação de carta de crédito SF -> SAP
 *  2 - Para realizar estorno (RI) das diárias que estão sendo reduzidas ou não utilizadas no cancelamento
 * Autor: Leonardo Barão
 * Data: 30/12/2024
 */
public class CriarCartaDeCreditoSAPUseCase {
    Carta_de_Credito__c cartaCredito;
    Item_de_manutencao__c itemDeManutencaoDiarias;
    Id contaId;
    List<Item_de_manutencao__c> itensValoresPagos = new List<Item_de_manutencao__c>();

    CartaDeCreditoRepository cartaCreditoRepo;
    CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;

    Log log;
    TokenSAP token;

    Boolean persistir = false;
<<<<<<< HEAD

    public CriarCartaDeCreditoSAPUseCase(Log log, TokenSAP token) {
        if (log == null) {
            this.log = new Log();
            this.persistir = true;
        } else { this.log = log; }
        
        this.token = token ?? new TokenSAP(this.log);
        this.cartaCreditoRepo = new CartaDeCreditoRepository();
        this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
    }

    public CriarCartaDeCreditoSAPUseCase(Id cartaCreditoId, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = this.cartaCreditoRepo.obterPorId(cartaCreditoId);
        this.contaId = this.cartaCredito.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Carta_de_Credito__c cartaDeCredito, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = cartaDeCredito;
        this.contaId = this.cartaCredito.Conta__c;
        System.debug('Entrei no construtor');
    }

    public CriarCartaDeCreditoSAPUseCase(Item_de_manutencao__c itemDeManutencaoDiarias, Log log, TokenSAP token) {
        this(log, token);
        this.itemDeManutencaoDiarias = itemDeManutencaoDiarias;
        this.contaId = this.itemDeManutencaoDiarias.Conta__c;
    }

    public void executar() {
        System.debug('Entrei no executar da use case');
        try {
            System.debug('Entrei no try da use case');
            criarDevolucaoSaidaNoSAP();
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            if (this.persistir) {
                this.log.setContaId(this.contaId);
                this.log.salvar();
=======

    public CriarCartaDeCreditoSAPUseCase(Log log, TokenSAP token) {
        if (log == null) {
            this.log = new Log();
            this.persistir = true;
        } else { this.log = log; }
        
        this.token = token ?? new TokenSAP(this.log);
        this.cartaCreditoRepo = new CartaDeCreditoRepository();
        this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
    }

    public CriarCartaDeCreditoSAPUseCase(Id cartaCreditoId, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = this.cartaCreditoRepo.obterPorId(cartaCreditoId);
        this.contaId = this.cartaCredito.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Carta_de_Credito__c cartaDeCredito, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = cartaDeCredito;
        this.contaId = this.cartaCredito.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Item_de_manutencao__c itemDeManutencaoDiarias, Log log, TokenSAP token) {
        this(log, token);
        this.itemDeManutencaoDiarias = itemDeManutencaoDiarias;
        this.contaId = this.itemDeManutencaoDiarias.Conta__c;
    }

    public void executar() {
        System.debug('Entrei no executar da use case');
        try {
            System.debug('Entrei no try da use case');
            criarDevolucaoSaidaNoSAP();
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            if (this.persistir) {
                this.log.setContaId(this.contaId);
                this.log.salvar();
            }
        }
    }

    private void criarDevolucaoSaidaNoSAP() {
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao>();

        if (this.cartaCredito != null) {
            if (this.itensValoresPagos.isEmpty()) {
                item.UnitPrice = this.cartaCredito.Valor_inicial__c;
                item.ItemCode = codeSAP.NotaDeEntradaItemCode__c;

                if(this.cartaCredito.Origem__c == CartaDeCreditoPickListsValues.BONIFICACAO_FIDELIZA){
                    item.ItemCode = codeSAP.CartaFidelizaItemCode__c;
                    item.CostingCode = codeSAP.CartaFidelizaCostingCode__c;
                    item.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue();
                    request.ControlAccount = codeSAP.CartaControlAccount__c;
                }else {
                    item.AgreementNo = this.cartaCredito.Caso__r?.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
                    item.CostingCode2 = this.cartaCredito.Caso__r?.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
                }
                
                request.DocumentLines.add(item);    
            } else { // utilizado para informar os itens de valores pagos da carta de cancelamento
                for (Item_de_manutencao__c imValorPago : this.itensValoresPagos) {
                    if (String.isEmpty(request.Comments)) {
                        request.Comments = imValorPago.Assinatura__r.Name;
                    } else {
                        request.Comments += '\r';
                        request.Comments += imValorPago.Assinatura__r.Name;
                    }
        
                    item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
                    item.ItemCode = codeSAP.NotaDeEntradaItemCode__c;
                    item.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue();
                    item.UnitPrice = imValorPago.ValorTotal__c;
                    item.Quantity = 1;
                    item.CostingCode = imValorPago.Assinatura__r.SBQQ__Product__r.Control_Account__c.toString();
                    item.AgreementNo = imValorPago.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
                    item.CostingCode2 = imValorPago.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
                    request.DocumentLines.add(item);
                }   
            }

            request.JournalMemo = String.format('Crédito gerado por manutenção de assinatura [{0}]', new String[] { this.cartaCredito.Caso__r.Assunto_do_Caso__c });

            if(this.cartaCredito.Origem__c == CartaDeCreditoPickListsValues.BONIFICACAO_FIDELIZA){
                request.JournalMemo = 'Crédito gerado por Bonificação Fideliza';
                request.Comments = 'Crédito gerado por Bonificação Fideliza';
            }

            request.CardCode = this.cartaCredito.Conta__r.Id_SAP_txt__c ?? this.cartaCredito.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(this.cartaCredito.Data_de_emissao__c);
            request.DocDueDate = String.valueOf(this.cartaCredito.Data_de_validade__c);
        } else if (this.itemDeManutencaoDiarias != null) {

            String tipoDeItemDeManutencao = '';

            if (this.itemDeManutencaoDiarias.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_NAO_UTILIZADAS) {
                tipoDeItemDeManutencao = 'não utilizada(s)';
            } else if (this.itemDeManutencaoDiarias.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ESTORNO_DIARIAS_UTILIZADAS) {
                tipoDeItemDeManutencao = 'utilizada(s)';
            }

            request.JournalMemo = String.format('Estorno de {0} diária(s) ' + tipoDeItemDeManutencao + ' gerado por manutenção de assinatura - {1} [{2}]', 
                                                new String[] { 
                                                    this.itemDeManutencaoDiarias.Quantidade__c.intValue().toString(),
                                                    this.itemDeManutencaoDiarias.Assinatura__r.Name,
                                                    this.itemDeManutencaoDiarias.Assunto__r.Name
                                                });
            request.CardCode = this.itemDeManutencaoDiarias.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiarias.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());
            request.ControlAccount = null;

            // item do estorno das diarias reduzidas proporcional
            item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.UnitPrice = this.itemDeManutencaoDiarias.ValorProporcional__c / this.itemDeManutencaoDiarias.Quantidade__c;
            item.Quantity = this.itemDeManutencaoDiarias.Quantidade__c.intValue();
            item.Usage = usagesSAP.UsageVendaPadrao__c.intValue();
            item.AgreementNo = this.itemDeManutencaoDiarias.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
            item.CostingCode2 = this.itemDeManutencaoDiarias.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
            request.DocumentLines.add(item);
        }
        
        executarIntegracaoDeCreditNotes(request);
    }

    private void executarIntegracaoDeCreditNotes(CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicao) {
        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(requisicao);

        if (response.obterDocEntry() != null) {
            if (this.cartaCredito != null) {
                this.cartaCredito.DocEntry_SAP__c = response.obterDocEntry().toString();
                this.cartaCredito.TransNum_SAP__c = response.obterTransNum().toString();
                this.cartaCredito.Criado_No_SAP__c = true;

                if (this.persistir) this.cartaCreditoRepo.atualizar(this.cartaCredito);
            } else if (this.itemDeManutencaoDiarias != null) {
                this.itemDeManutencaoDiarias.DocEntry__c = response.obterDocEntry().toString();
                this.itemDeManutencaoDiarias.DocNum__c = response.obterDocNum().toString();
                this.itemDeManutencaoDiarias.TransNum__c = response.obterTransNum().toString();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            }
        }
    }

<<<<<<< HEAD
    private void criarDevolucaoSaidaNoSAP() {
        System.debug('Entrei no criarDevolucaoSaidaNoSAP');
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao>();

        System.debug('Carta::: ' + this.cartaCredito);

        if (this.cartaCredito != null) {
            if (this.itensValoresPagos.isEmpty()) {
                item.UnitPrice = this.cartaCredito.Valor_inicial__c;
                item.ItemCode = codeSAP.NotaDeEntradaItemCode__c;

                if(this.cartaCredito.Origem__c == CartaDeCreditoPickListsValues.BONIFICACAO_FIDELIZA){
                    item.ItemCode = codeSAP.CartaFidelizaItemCode__c;
                    item.CostingCode = codeSAP.CartaFidelizaCostingCode__c;
                    item.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue();
                    request.ControlAccount = codeSAP.CartaControlAccount__c;
                }else {
                    item.AgreementNo = this.cartaCredito.Caso__r?.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
                    item.CostingCode2 = this.cartaCredito.Caso__r?.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
                }
                
                request.DocumentLines.add(item);    
            } else { // utilizado para informar os itens de valores pagos da carta de cancelamento
                for (Item_de_manutencao__c imValorPago : this.itensValoresPagos) {
                    if (String.isEmpty(request.Comments)) {
                        request.Comments = imValorPago.Assinatura__r.Name;
                    } else {
                        request.Comments += '\r';
                        request.Comments += imValorPago.Assinatura__r.Name;
                    }
        
                    item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
                    item.ItemCode = codeSAP.NotaDeEntradaItemCode__c;
                    item.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue();
                    item.UnitPrice = imValorPago.ValorTotal__c;
                    item.Quantity = 1;
                    item.CostingCode = imValorPago.Assinatura__r.SBQQ__Product__r.Control_Account__c.toString();
                    item.AgreementNo = imValorPago.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
                    item.CostingCode2 = imValorPago.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
                    request.DocumentLines.add(item);
                }   
            }

            request.JournalMemo = String.format('Crédito gerado por manutenção de assinatura [{0}]', new String[] { this.cartaCredito.Caso__r.Assunto_do_Caso__c });

            if(this.cartaCredito.Origem__c == CartaDeCreditoPickListsValues.BONIFICACAO_FIDELIZA){
                request.JournalMemo = 'Crédito gerado por Bonificação Fideliza';
                request.Comments = 'Crédito gerado por Bonificação Fideliza';
            }

            request.CardCode = this.cartaCredito.Conta__r.Id_SAP_txt__c ?? this.cartaCredito.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(this.cartaCredito.Data_de_emissao__c);
            request.DocDueDate = String.valueOf(this.cartaCredito.Data_de_validade__c);
        } else if (this.itemDeManutencaoDiarias != null) {

            String tipoDeItemDeManutencao = '';

            if (this.itemDeManutencaoDiarias.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DIARIAS_NAO_UTILIZADAS) {
                tipoDeItemDeManutencao = 'não utilizada(s)';
            } else if (this.itemDeManutencaoDiarias.RecordTypeId == ItemDeManutencaoTipoDeRegistro.ESTORNO_DIARIAS_UTILIZADAS) {
                tipoDeItemDeManutencao = 'utilizada(s)';
            }

            request.JournalMemo = String.format('Estorno de {0} diária(s) ' + tipoDeItemDeManutencao + ' gerado por manutenção de assinatura - {1} [{2}]', 
                                                new String[] { 
                                                    this.itemDeManutencaoDiarias.Quantidade__c.intValue().toString(),
                                                    this.itemDeManutencaoDiarias.Assinatura__r.Name,
                                                    this.itemDeManutencaoDiarias.Assunto__r.Name
                                                });
            request.CardCode = this.itemDeManutencaoDiarias.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiarias.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());
            request.ControlAccount = null;

            // item do estorno das diarias reduzidas proporcional
            item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.UnitPrice = this.itemDeManutencaoDiarias.ValorProporcional__c / this.itemDeManutencaoDiarias.Quantidade__c;
            item.Quantity = this.itemDeManutencaoDiarias.Quantidade__c.intValue();
            item.Usage = usagesSAP.UsageVendaPadrao__c.intValue();
            item.AgreementNo = this.itemDeManutencaoDiarias.Assinatura__r?.SBQQ__Contract__r?.ID_Assinatura_SAP__c;
            item.CostingCode2 = this.itemDeManutencaoDiarias.Assinatura__r?.SBQQ__Product__r?.Categoria_SAP__c;
            request.DocumentLines.add(item);
        }

        System.debug('Request::: ' + request);
        
        executarIntegracaoDeCreditNotes(request);
    }

    private void executarIntegracaoDeCreditNotes(CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicao) {
        System.debug('Entrei no executarIntegracaoDeCreditNotes');
        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(requisicao);
        System.debug('Response::: ' + response);

        if (response.obterDocEntry() != null) {
            if (this.cartaCredito != null) {
                this.cartaCredito.DocEntry_SAP__c = response.obterDocEntry().toString();
                this.cartaCredito.TransNum_SAP__c = response.obterTransNum().toString();
                this.cartaCredito.Criado_No_SAP__c = true;

                if (this.persistir) this.cartaCreditoRepo.atualizar(this.cartaCredito);
            } else if (this.itemDeManutencaoDiarias != null) {
                this.itemDeManutencaoDiarias.DocEntry__c = response.obterDocEntry().toString();
                this.itemDeManutencaoDiarias.DocNum__c = response.obterDocNum().toString();
                this.itemDeManutencaoDiarias.TransNum__c = response.obterTransNum().toString();
            }
        }
    }

    public Carta_de_Credito__c obterCartaDeCreditoAtualizada() {
        return this.cartaCredito;
    }

=======
    public Carta_de_Credito__c obterCartaDeCreditoAtualizada() {
        return this.cartaCredito;
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public void definirItensDeValoresPagosParaCartaDeCancelamento(List<Item_de_manutencao__c> itensValoresPagos) {
        this.itensValoresPagos = itensValoresPagos;
    }
}