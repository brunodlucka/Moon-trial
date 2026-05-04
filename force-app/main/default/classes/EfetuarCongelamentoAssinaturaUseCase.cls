public class EfetuarCongelamentoAssinaturaUseCase {

    public class EfetuarCongelamentoAssinaturaException extends Exception {}

    public static final String ATIVO = 'active';
    public static final String INATIVO = 'inactive';
    SubscriptionRepository subRepo;
    ContractRepository conRepo;
    CaseRepository caseRepo;
    ProdutoAssinaturaVindiCallout produtoCallout;
    DescontoAssinaturaVindiCallout descontoCallout;
    AssinaturaVindiCallout assinaturaCallout;
    Log log;
    AssetRepository assetRepo;

    public EfetuarCongelamentoAssinaturaUseCase() {
        this.subRepo = new SubscriptionRepository();
        this.conRepo = new ContractRepository();
        this.caseRepo = new CaseRepository();
        this.log = new Log();
        this.produtoCallout = new ProdutoAssinaturaVindiCallout(log);
        this.descontoCallout = new DescontoAssinaturaVindiCallout(log);
        this.assinaturaCallout =  new AssinaturaVindiCallout(log);
        this.assetRepo = new AssetRepository();
    }

    public void executar(ParametrosProcesso parametroProcesso) {
        List<SBQQ__Subscription__c> assinaturas = subRepo.obterPorId(parametroProcesso.idsAssinatura);
        Case caso = caseRepo.obterPorId(parametroProcesso.idCaso);
        Set<Id> idsContrato = obterContratosId(assinaturas);
        List<Contract> contratos = conRepo.obterPor(idsContrato);
        Map<Id, Contract> mapContrato = obterContratosPorId(contratos);
        List<Contract> listaContratos = new List<Contract>();
<<<<<<< HEAD
        List<Contract> listaContratosFuturos = new List<Contract>();
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Map<String,Date> vindiIdDataVencimentoMap = new Map<String,Date>();
        List<String> produtosParaAgendar = new List<String>();
        Map<Id,Contract> contratoParaAtualizarMap = new Map<Id,Contract>();
        Date dataFimCongelamentoCaso;

<<<<<<< HEAD
        Set<Id> assinaturaFuturaIds = new Set<Id>();
        List<SBQQ__Subscription__c> assinaturasFuturasParaAtualizar = new List<SBQQ__Subscription__c>();

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        for(SBQQ__Subscription__c ass : assinaturas) {

            Date dataFimCongelamento;
            String vindiId = ass.SBQQ__Account__r.Id_Assinatura_Vindi__c;

            if(String.isNotEmpty(vindiId) && !vindiIdDataVencimentoMap.containsKey(vindiId)){

                AssinaturaVindiCallout.SubscriptionResponse subResponse = assinaturaCallout.obterAssinatura(vindiId);
                if(subResponse?.subscription?.obterDataVencimentoFormatada() != null){
                    vindiIdDataVencimentoMap.put(vindiId,subResponse.subscription.obterDataVencimentoFormatada());
                }
                
            }

            ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
            ProdutoAssinaturaVindiCallout.ProductItemResponse resposta = produtoCallout.obterPorItemDaAssinatura(ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);

            if(resposta.integrouComSucesso() && resposta.product_item.obterQuantidadeDeParcelasRestantes() > 0){
                productItem.id = ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
                productItem.status = INATIVO;
                ProdutoAssinaturaVindiCallout.ProductItemResponse retorno = produtoCallout.atualizarQuantidadeProduto(productItem);

                if(retorno.integrouComSucesso()){
                    produtosParaAgendar.add(ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                }else {
                    throw new EfetuarCongelamentoAssinaturaException('Atenção: Houve falha na integração com a Vindi para inativação do Produto: ' + ass.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                }
                
            }
            
            Contract contrato = mapContrato.get(ass.SBQQ__Contract__c);

            if(!contratoParaAtualizarMap.containsKey(contrato.Id)){

                contratoParaAtualizarMap.put(contrato.Id, contrato);

                contrato.ContractTerm = contrato.ContractTerm + parametroProcesso.quantidadeDeMesesParaCongelamento;
                contrato.Meses_de_congelamento__c = parametroProcesso.quantidadeDeMesesParaCongelamento;
                contrato.Data_inicio_congelamento__c = Date.today();

                dataFimCongelamento = vindiIdDataVencimentoMap.get(vindiId)?.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento) 
                                    ?? contrato.Data_inicio_congelamento__c.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);

                dataFimCongelamentoCaso = dataFimCongelamento;
                contrato.Data_fim_congelamento__c = dataFimCongelamento;

                listaContratos.add(contrato);
            }
<<<<<<< HEAD

            if(ass.AssinaturaFutura__c != null && ass.AssinaturaFutura__r.SBQQ__Contract__c != null){
                assinaturaFuturaIds.add(ass.AssinaturaFutura__c);

                Contract contratoFuturo = new Contract(Id = ass.AssinaturaFutura__r.SBQQ__Contract__c);
                contratoFuturo.StartDate = ass.AssinaturaFutura__r.SBQQ__Contract__r.StartDate.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
                listaContratosFuturos.add(contratoFuturo);

                SBQQ__Subscription__c subFutura = new SBQQ__Subscription__c(Id = ass.AssinaturaFutura__c);
                subFutura.SBQQ__SubscriptionStartDate__c = ass.AssinaturaFutura__r.SBQQ__SubscriptionStartDate__c.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
                subFutura.SBQQ__SubscriptionEndDate__c = ass.AssinaturaFutura__r.SBQQ__SubscriptionEndDate__c.addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
                assinaturasFuturasParaAtualizar.add(subFutura);
            }
        }

        if(!listaContratos.isEmpty()) {

            if(produtosParaAgendar.size() > 0){
                Date dataReativacao = dataFimCongelamentoCaso != null ? dataFimCongelamentoCaso : Date.today().addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
                caso.DataFimCongelamento__c = dataReativacao;
                caso.ProdutosCongelados__c = String.join(produtosParaAgendar, ', ');
            }

            caso.Status = CasePickListsValues.FINALIZADO;
            caso.Contrato_filho_congelado__c = listaContratos[0].Id;
            caso.Toggle__c = true;
            caseRepo.atualizar(caso);
            listaContratos.addAll(listaContratosFuturos);
            conRepo.atualizar(listaContratos);
            subRepo.atualizar(assinaturasFuturasParaAtualizar);
            atualizarAtivos(parametroProcesso.idsAssinatura, assinaturaFuturaIds);
            EfetuarCongelamentoAssinaturaUseCase.atualizarNoSAP(parametroProcesso.idsAssinatura, parametroProcesso.quantidadeDeMesesParaCongelamento);
        }
    }

    public void atualizarAtivos(List<Id> idAssinaturas, Set<Id> assinaturaFuturaIds){
        
        idAssinaturas.addAll(assinaturaFuturaIds);
        List<Asset> ativos = assetRepo.obterDisponiveisEReservadosPorAssinatura(new Set<Id>(idAssinaturas));
        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (Asset ativo : ativos) {
            if(ativo.AtivoFuturo__c) ativo.Data_Validade_Inicio__c = ativo.SBQQ__CurrentSubscription__r.SBQQ__StartDate__c;
            ativo.Data_Validade_Fim__c = ativo.SBQQ__CurrentSubscription__r.SBQQ__EndDate__c;
            ativosParaAtualizar.add(ativo);
        }

=======
        }

        if(!listaContratos.isEmpty()) {

            if(produtosParaAgendar.size() > 0){
                Date dataReativacao = dataFimCongelamentoCaso != null ? dataFimCongelamentoCaso : Date.today().addMonths(parametroProcesso.quantidadeDeMesesParaCongelamento);
                caso.DataFimCongelamento__c = dataReativacao;
                caso.ProdutosCongelados__c = String.join(produtosParaAgendar, ', ');
            }

            caso.Status = CasePickListsValues.FINALIZADO;
            caso.Contrato_filho_congelado__c = listaContratos[0].Id;
            caso.Toggle__c = true;
            caseRepo.atualizar(caso);
            conRepo.atualizar(listaContratos);
            atualizarAtivos(parametroProcesso.idsAssinatura);
            EfetuarCongelamentoAssinaturaUseCase.atualizarNoSAP(parametroProcesso.idsAssinatura, parametroProcesso.quantidadeDeMesesParaCongelamento);
        }
    }

    public void atualizarAtivos(List<Id> idAssinaturas){
        
        List<Asset> ativos = assetRepo.obterDisponiveisEReservadosPorAssinatura(new Set<Id>(idAssinaturas));
        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (Asset ativo : ativos) {
            ativo.Data_Validade_Fim__c = ativo.SBQQ__CurrentSubscription__r.SBQQ__EndDate__c;
            ativosParaAtualizar.add(ativo);
        }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        if(ativosParaAtualizar.size() > 0 ) assetRepo.atualizar(ativosParaAtualizar);

    }
    
    @future(callout=true)
    public static void atualizarNoSAP(List<Id> idAssinaturas, Integer quantidadeDeMesesParaCongelamento) {

        System.debug('<<<<< atualizarNoSAP >>>>>>>');

        SubscriptionRepository subRepo = new SubscriptionRepository();
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        List<SBQQ__Subscription__c> assinaturas = subRepo.obterPorId(idAssinaturas);

        try {

            Set<Id> contaIds = new Set<Id>();

            for(SBQQ__Subscription__c assinatura : assinaturas){
                contaIds.add(assinatura.SBQQ__Account__c);
            }

            List<Contract> contratosAtivos = new ContractRepository().obterContratosAtivosNaoCongeladosPorContas(contaIds);
            Map<String, Contract> contaContrato = new Map<String, Contract>();

            for (Contract contrato : contratosAtivos) {
                contaContrato.put(contrato.AccountId, contrato);
            }

            for(SBQQ__Subscription__c assinatura : assinaturas) {

                String contaId = assinatura.SBQQ__Account__c;
                String docEntryId = assinatura.SBQQ__OriginalQuoteLine__r.DocEntry__c;
                if(docEntryId == null) continue;

                ParcelinhaSAPCallout parcelinhaSAPCallout = new ParcelinhaSAPCallout(log,token);
                ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log,token);
                ParcelinhaSAPCallout.ParcelinhaResponse response = parcelinhaSAPCallout.obterParcelinhas(docEntryId);

                if(response == null && response.value.isEmpty()) continue;

                Request request = new Request();
                List<Parcelinha> parcelinhasParaAtualizar = new List<Parcelinha>();

                for (ParcelinhaSAPCallout.Parcelinha parcelinha : response.value) {

                    String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                    Date dataVencParcelinha = Date.valueOf(dataPadrao);
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    if(dataVencParcelinha > Date.today() && saldoParcelinha > 0){

                        Parcelinha parcelinhaParaAtualizar = new Parcelinha();
                        parcelinhaParaAtualizar.InstallmentId = String.ValueOf(parcelinha.InstlmntID);
                        parcelinhaParaAtualizar.U_DueDate = dataVencParcelinha.addMonths(quantidadeDeMesesParaCongelamento);

                        //Verifica se há contrato ativo na Conta, pois em caso de Congelamento Total não há necessidade de ajustar o Ciclo de Cobrança.
                        if(parcelinha.U_MON_CicloCobranca != null && contaContrato.containsKey(contaId)){
                            parcelinhaParaAtualizar.U_MON_CicloCobranca = parcelinha.U_MON_CicloCobranca + quantidadeDeMesesParaCongelamento;
                        }
                        

                        parcelinhasParaAtualizar.add(parcelinhaParaAtualizar);
                    }
                }

                if (parcelinhasParaAtualizar.size() > 0) {
                    request.DocumentInstallments = parcelinhasParaAtualizar;
                }
                Integer statusCode = parcelaSAPCallout.atualizar(docEntryId, JSON.serialize(request,true));

                log.setContaId(contaId);
            }
        }
        catch (Exception ex) {
            System.debug('ex.getMessage() ---> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() ---> ' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
        }finally {
            log.salvar();
        }
    }

    public class Request{
        public Parcelinha[] DocumentInstallments { get; set; }
    }

    public class Parcelinha {
        public String InstallmentId { get; set; }
        public Date U_DueDate { get; set; }
        public Integer U_MON_CicloCobranca { get; set; }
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