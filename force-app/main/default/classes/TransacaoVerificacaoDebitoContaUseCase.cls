public class TransacaoVerificacaoDebitoContaUseCase {
    Map<Id,Opportunity> oldRecordMap;
    List<Opportunity> newRecordList;

    public TransacaoVerificacaoDebitoContaUseCase(Map<Id,Opportunity>oldRecordMap, List<Opportunity>newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for(Opportunity op : newRecordList){
             if(alterouFaseOportunidadePara(OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, oldRecordMap, op) && !solicitouValidacaoDebitoEmConta(op)) {
                System.enqueueJob(new TransicaoVerificacao(op));
            }
        }
    }
    private Boolean solicitouValidacaoDebitoEmConta(Opportunity opp) {return opp.IdVindiFatura__c != null;}
    private Boolean alterouFaseOportunidadePara(String newStage, Map<Id,Opportunity> oldRecordMap, Opportunity newOpp){
        return oldRecordMap.get(newOpp.Id).StageName != newOpp.StageName && newOpp.StageName == newStage;
    }

    public class TransicaoVerificacao  implements Queueable, Database.AllowsCallouts {
        private final String PER_UNIT = 'per_unit';
        private final String UM = '1';
        private final String FORMA_PAGAMENTO_INCOMPATIVEL = 'Não foi possível afetuar a criação de uma fatura avulsa na Vindi. Processo permitido somente para cotação com forma de pagamento do tipo Débito em Conta.';
        private final String PRODUTO_VERIFICACAO_INEXISTENTE = 'Produto de Verificação(ProductCode=TAXAVERIFICACAO) não encontrado.';
        FaturaVindiCallout faturaVindiCallout;
        QuoteRepository quoteRepo;
        OpportunityRepository opportunityRepo;
        AccountRepository accountRepo;
        PricebookEntryRepository pricebookEntryRepo;
        SBQQ__Quote__c quote;
        Opportunity opportunity;

        public TransicaoVerificacao(Opportunity opportunity) {
            this.opportunity = opportunity;
            this.faturaVindiCallout = new FaturaVindiCallout();
            this.quoteRepo = new QuoteRepository();
            this.accountRepo = new AccountRepository();
            this.pricebookEntryRepo = new PricebookEntryRepository();
            this.opportunityRepo = new OpportunityRepository();
        }

        public void execute(QueueableContext context) {
            try {
                this.quote = this.quoteRepo.obterPorId(this.opportunity.SBQQ__PrimaryQuote__c);

                if(naoExistirCotacao() || formaPagamentoNaoForDebitoConta())
                    throw new GenericException(FORMA_PAGAMENTO_INCOMPATIVEL);

                Account account = this.accountRepo.obterPorId(this.opportunity.AccountId);
                PricebookEntry entradaProdutoVerificacao = this.pricebookEntryrepo.obterPor(ConfiguracaoEmpresaUtils.obterStandardPricebookId(), ConfiguracaoEmpresaUtils.PRODUTO_TAXA_VERIFICACAO);

                if(entradaProdutoVerificacao == null)
                    throw new GenericException(PRODUTO_VERIFICACAO_INEXISTENTE);

                String identificador = Datetime.now().getTime().format();
                FaturaVindiCallout.Bill bill = montarRequisicaoFaturaAvulsa(entradaProdutoVerificacao, account, identificador);
                FaturaVindiCallout.BillResponse response = this.faturaVindiCallout.cadastrar(bill);
                if(!response.falhaNaChamada()) {
                    this.opportunity = this.opportunityRepo.obterPorId(this.opportunity.Id);
                    this.opportunity.IdVindiFatura__c = response.bill.id;
                    this.opportunity.Epoch_Vindi_Fatura__c = identificador;
                    this.opportunityRepo.atualizar(this.opportunity);
                }

                this.faturaVindiCallout.salvarLogs(this.quote);
            } catch (Exception ex) {
                new Log().excecao(ex, quote);
            }
        }

        private Boolean naoExistirCotacao() {return this.quote == null;}
        private Boolean formaPagamentoNaoForDebitoConta() {return this.quote.Forma_de_Pagamento__c != OpportunityPickListsValues.DEBITO_CONTA;}

        private FaturaVindiCallout.Bill montarRequisicaoFaturaAvulsa(PricebookEntry entradaProdutoVerificacao, Account account, String identificador) {
            FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
            bill.customer_id = account.id_Vindi__c;
            bill.code = identificador;
            //bill.due_at = '';//Não preencher
            bill.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(this.opportunity.Banco__c);
            bill.billing_at = String.valueOf(Date.today());
            
            FaturaVindiCallout.BillItem item = new FaturaVindiCallout.BillItem();
            item.product_id = entradaProdutoVerificacao.Product2.IdVindi__c;
            item.quantity = UM;
            item.amount = entradaProdutoVerificacao.UnitPrice.toPlainString();
            
            FaturaVindiCallout.PricingSchema priceSchema = new FaturaVindiCallout.PricingSchema();
            priceSchema.price = entradaProdutoVerificacao.UnitPrice.toPlainString();
            priceSchema.schema_type = PER_UNIT;
            
            item.pricing_schema = priceSchema;
            bill.bill_items = new List<FaturaVindiCallout.BillItem>{item};
            return bill;
           }
    }
}