public class EfetuarCongelamentoAssinaturaUseCase {
    public static final String ATIVO = 'active';
    SubscriptionRepository subRepo;
    ContractRepository conRepo;
    CaseRepository caseRepo;
    ProdutoAssinaturaVindiCallout produtoCallout;
    DescontoAssinaturaVindiCallout descontoCallout;
    Log log;

    public EfetuarCongelamentoAssinaturaUseCase() {
        this.subRepo = new SubscriptionRepository();
        this.conRepo = new ContractRepository();
        this.caseRepo = new CaseRepository();
        this.log = new Log();
        this.produtoCallout = new ProdutoAssinaturaVindiCallout(log);
        this.descontoCallout = new DescontoAssinaturaVindiCallout(log);   
    }
    
    public void executar(ParametrosProcesso parametroProcesso) {
        
        System.debug('EfetuarCongelamentoAssinaturaUseCase: ' );
        List<SBQQ__Subscription__c> assinaturas = subRepo.obterPorId(parametroProcesso.idsAssinatura);
        Case caso = caseRepo.obterPorId(parametroProcesso.idCaso);
        Set<Id> idsContrato = obterContratosId(assinaturas);
        List<Contract> contratos = conRepo.obterPor(idsContrato);
        Map<Id, Contract> mapContrato = obterContratosPorId(contratos);
        List<Contract> listaContratos = new List<Contract>();
        System.debug('assinaturas: ' +assinaturas);
        
        for(SBQQ__Subscription__c ass : assinaturas) {
            ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
            ProdutoAssinaturaVindiCallout.ProductItemResponse resposta = produtoCallout.obterPorItemDaAssinatura(ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            System.debug('resposta: ' +resposta);
            //productItem.product_id = ass.SBQQ__QuoteLine__r.Id_Assinatura_Vindi__c;
            productItem.cycles = resposta.product_item.cycles + parametroProcesso.quantidadeDeMesesParaCongelamento;
            productItem.id = ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
            productItem.status = resposta.product_item.status;
            productItem.quantity = resposta.product_item.quantity;
            System.debug('productItem: ' +productItem.cycles);
            
            ProdutoAssinaturaVindiCallout.ProductItemResponse retorno = produtoCallout.atualizarQuantidadeProduto(productItem);
            System.debug('retorno: ' +retorno);
            
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = integer.ValueOf(ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = '100';
            desconto.cycles = parametroProcesso.quantidadeDeMesesParaCongelamento;
            System.debug('desconto: ' +desconto);
            DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoCallout.adicionarDescontoNaAssinatura(desconto);
            System.debug('GABRIEL >>>>> descontoResponse >>>>> ' + descontoResponse);
            
            Contract contrato = mapContrato.get(ass.SBQQ__Contract__c);
            /*CAMPO EXCLUIDO 19-10-2022 
            contrato.Congelamento_realizado__c = true;
            */

            //ass.SBQQ__Contract__r.EndDate = ass.SBQQ__Contract__r.EndDate.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
            contrato.ContractTerm = contrato.ContractTerm + parametroProcesso.quantidadeDeMesesParaCongelamento;
            contrato.Meses_de_congelamento__c = parametroProcesso.quantidadeDeMesesParaCongelamento;
            contrato.Data_inicio_congelamento__c = Date.today().toStartOfMonth().addMonths(1);
            
            Date calculoFimCongelamento = contrato.Data_inicio_congelamento__c.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
            Integer numberOfDays = Date.daysInMonth(calculoFimCongelamento.year(), calculoFimCongelamento.month());
            contrato.Data_fim_congelamento__c = Date.newInstance(calculoFimCongelamento.year(), calculoFimCongelamento.month(), numberOfDays);

            if(!listaContratos.Contains(contrato)){
                listaContratos.add(contrato);
            }
        }
        
        if(!listaContratos.isEmpty()) {
            caso.Status = CasePickListsValues.FINALIZADO;
            caso.Contrato_filho_congelado__c = listaContratos[0].Id;
            caseRepo.atualizar(caso);
            conRepo.atualizar(listaContratos);
        }

    }

    public class ParametrosProcesso {
        public List<Id> idsAssinatura;
        public Integer quantidadeDeMesesParaCongelamento;
        public String idCaso;
    }

    private static Set<Id> obterContratosId(List<SBQQ__Subscription__c> listAssinaturas){
        Set<Id> setContratos = new Set<Id>();
        for(SBQQ__Subscription__c ass : listAssinaturas) {
            Id contratoId = ass.SBQQ__Contract__c;

            setContratos.add(contratoId);
        }
        return setContratos;
    }

    private static Map<id, Contract> obterContratosPorId(List<Contract> listContratos) {
        Map<Id, Contract> mapContratos = new Map<Id, Contract>();
        for(Contract contratos : listContratos) {
            mapContratos.put(contratos.Id, contratos);
        }
        return mapContratos;
    }
}