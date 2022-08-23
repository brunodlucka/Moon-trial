/**
 * @Author: Gabriel Oliveira 
 * @Descrição: Trigger referente ao processo de Conversão de Diárias.
 ************* Esta Classe é responsável por criar uma Fatura Avulsa na Vindi quando o Status do Resgate for alterado para
 ************* para Aguardando Pagamento e a diferença a pagar seja maior que 5 reais.
 ************* Caso a diferença seja menor que 5 reais, a classe responsável é a FinalizarProcessoConversaoUseCase.
 * @Data: 01/02/2022
 */

public class FaturaVindiConversaoUseCase {
    List<Resgate__c> newRecordList;
    Map<Id, Resgate__c> oldRecordMap;
    AssetRepository assetRepo;

    private static final String PER_UNIT = 'per_unit';
    private static final String UM = '1';
    private static final String CREDIT_CARD = 'credit_card';

    public FaturaVindiConversaoUseCase(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
        this.assetRepo = new AssetRepository();
    }

    public void executar() {
        for(Resgate__c resgate : this.newRecordList) {
            if(atendeRequisitosParaIntegracao(resgate, this.oldRecordMap)) {
                System.enqueueJob(new FaturaVindiConversao(resgate));
            }
        }
    }

    private Boolean atendeRequisitosParaIntegracao(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.AGUARDANDO_PAGAMENTO && 
            resgate.Status__c == ResgatePickListsValues.AGUARDANDO_PAGAMENTO && 
            String.isBlank(resgate.IdVindiFatura__c) &&
            resgate.Diferenca__c > Decimal.valueOf(ConfiguracaoEmpresaUtils.obterDiferencaValorConversao()) &&
            resgate.RecordTypeId == ConfiguracaoEmpresaUtils.CONVERSAO_RT;
    }

    public class FaturaVindiConversao implements Queueable, Database.AllowsCallouts {

        Resgate__c resgate;
        ResgateRepository resgateRepo;
        AssetRepository assetRepo;
        ProductRepository productRepo;
        CaseRepository caseRepo;
        AccountRepository accountRepo;
        FaturaVindiCallout faturaVindiCallout;
        Log log;

        public FaturaVindiConversao(Resgate__c resgate) {
            this.resgate = resgate;
            this.resgateRepo = new ResgateRepository();
            this.assetRepo = new AssetRepository();
            this.productRepo = new ProductRepository();
            this.caseRepo = new CaseRepository();
            this.accountRepo = new AccountRepository();
            this.faturaVindiCallout = new FaturaVindiCallout();
            this.log = new Log();
        }

        public void execute(QueueableContext context) {
            try {
                resgate = this.resgateRepo.obterPorId(resgate.Id);
                Case caso = this.caseRepo.obterPorId(resgate.Caso__c);
                Account conta = this.accountRepo.obterPorId(resgate.Conta__c);
                Product2 produtoConversao = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_CONVERSAO);

                FaturaVindiCallout.BillResponse billResponse = criarFaturaAvulsaCallOut(resgate, conta, produtoConversao);

                if(!billResponse.falhaNaChamada()) {
                    resgate.Fatura__c = billResponse.bill.url;
                    resgate.IdVindiFatura__c = billResponse.bill.id;
                    this.resgateRepo.atualizar(resgate);

                    caso.Status = CasePickListsValues.EM_ANDAMENTO;
                    this.caseRepo.atualizar(caso);
                }
                this.faturaVindiCallout.salvarLogs(conta.Id);

            } catch (Exception e) {
                new Log().excecao(e);
            }
        }

        public FaturaVindiCallout.BillResponse criarFaturaAvulsaCallOut(Resgate__c resgate, Account conta, Product2 produtoConversao) {
            FaturaVindiCallout.Bill bill = montarRequisicaoFaturaAvulsa(conta, resgate.Diferenca__c, produtoConversao);
            FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.cadastrar(bill);

            return billResponse;
        }
    
        private FaturaVindiCallout.Bill montarRequisicaoFaturaAvulsa(Account conta, Decimal diferencaAPagar, Product2 produtoConversao) {
            FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
            bill.customer_id = conta.Id_Vindi__c;
            bill.payment_method_code = CREDIT_CARD;

            FaturaVindiCallout.BillItem item = new FaturaVindiCallout.BillItem();
            item.product_id = produtoConversao.IdVindi__c;
            item.quantity = UM;
            item.amount = String.valueOf(diferencaAPagar);
    
            FaturaVindiCallout.PricingSchema priceSchema = new FaturaVindiCallout.PricingSchema();
            priceSchema.price = String.valueOf(diferencaAPagar);
            priceSchema.schema_type = PER_UNIT;

            item.pricing_schema = priceSchema;
            bill.bill_items = new List<FaturaVindiCallout.BillItem>{item};

            return bill;
        }
    }
}