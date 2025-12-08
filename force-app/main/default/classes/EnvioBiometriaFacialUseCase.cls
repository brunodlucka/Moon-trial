public class EnvioBiometriaFacialUseCase implements Queueable, Database.AllowsCallouts {

    Opportunity oportunidade;
    Log log;

    public EnvioBiometriaFacialUseCase(Opportunity oportunidade) {
        this.oportunidade = oportunidade;
        this.log = new Log();
    }

    public void execute(QueueableContext context) {

        System.debug('Executando EnvioBiometriaFacialUseCase');

        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.Id = oportunidade.Id;

        Integer contadorRetry = Integer.valueOf(oportunidade.ContadorEnvioBiometriaFacialRetry__c);
        System.debug('Contador retry inicial::: ' + contadorRetry);

        System.debug('Opportunity instanciada::: ' + oportunidadeParaAtualizar);

        try {
            String token = ClearSaleBiometriaCacheTokenManager.getValidToken(this.log);

            String transactionId = criarTransaction(token);
            
            System.debug('Transaction Id::: ' + transactionId);

            if(transactionId != null) {

                System.debug('Obteve transaction Id');

                String urlBiometria = obterBiometriaURL(transactionId, token);

                if(urlBiometria != null) {                    
                                
                    oportunidadeParaAtualizar.ClearSaleTransactionId__c = transactionId;
                    oportunidadeParaAtualizar.Biolink__c = urlBiometria;

                    enviarEmail();

                } else {
                    System.debug('URL Biometria nulo, incrementando contador');
                    oportunidadeParaAtualizar.ContadorEnvioBiometriaFacialRetry__c = contadorRetry != null ? contadorRetry+=1 : 1;
                    System.debug('Contador no else::: ' + oportunidadeParaAtualizar.ContadorEnvioBiometriaFacialRetry__c);
                }

            }

        } catch (Exception e) {
            System.debug('Catch');
            this.log.excecaoSemSalvar(e);
            oportunidadeParaAtualizar.ContadorEnvioBiometriaFacialRetry__c = contadorRetry != null ? contadorRetry+=1 : 1;
            System.debug('Contador no catch::: ' + oportunidadeParaAtualizar.ContadorEnvioBiometriaFacialRetry__c);
        } finally{
            this.log.setContaId(oportunidade.AccountId);
            this.log.salvar();
            System.debug('Opportunity antes do update::: ' + oportunidadeParaAtualizar);
            update oportunidadeParaAtualizar;
        }
    }

    private String obterBiometriaURL(String transactionId, String token){

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        HttpRestBuilder montador = new HttpRestBuilder();

        String corpoRequisicao = construirCorpoRequisicao('biometrics');

        montador.setCustomSettings('PostBioLinkClearSaleBiometriaAPI')
                .setHeader(cabecalhos)
                .setBody(corpoRequisicao)
                .mergeEndpointField('{id}', transactionId);
        
        HttpResponse resposta = montador.send();

        if(resposta.getStatusCode() == 201){

            Map<String,Object> biometriaMap = (Map<String,Object>) JSON.deserializeUntyped(resposta.getBody());
            String urlBiometria = (String) biometriaMap.get('url');

            this.log.add(montador.getHttpRequest(), resposta, LogTipo.BIOMETRIA_CLEAR_SALE);

            return urlBiometria;

        }else {
            Account conta = new Account();
            conta.Id = oportunidade.AccountId;
            this.log.add(conta,'Exceção', corpoRequisicao, resposta.getBody());
            return null;
        }

    }

    private String criarTransaction(String token){

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        HttpRestBuilder montador = new HttpRestBuilder();

        String corpoRequisicao = construirCorpoRequisicao('transaction');

        montador.setCustomSettings('PostTransactionClearSaleBiometriaAPI')
                .setHeader(cabecalhos)
                .setBody(corpoRequisicao);
        
        HttpResponse resposta = montador.send();

        if(resposta.getStatusCode() == 201){

            Map<String,Object> transactionMap = (Map<String,Object>) JSON.deserializeUntyped(resposta.getBody());
            String transactionId = (String) transactionMap.get('id');

            this.log.add(montador.getHttpRequest(), resposta, LogTipo.BIOMETRIA_CLEAR_SALE);
            
            return transactionId;

        }else {
            Account conta = new Account();
            conta.Id = oportunidade.AccountId;
            this.log.add(conta,'Exceção', corpoRequisicao, resposta.getBody());
            return null;
        }
        
    }

    public String construirCorpoRequisicao(String tipo){

        switch on tipo {
            when 'transaction' {
                CorpoTransaction corpo = new CorpoTransaction();
                corpo.document = oportunidade.CPF__c;
                corpo.documentType = 'CPF';
                return JSON.serialize(corpo);
            }
            when 'biometrics' {
                CorpoBiometrics corpo = new CorpoBiometrics();
                corpo.birthdate = oportunidade.DataDeNascimentoDoCliente__c;
                corpo.Name = oportunidade.Name;
                return JSON.serialize(corpo);
            }
        }
        return null;
    }

    public class CorpoBiometrics{
        public String Name { get; set; }
        public String birthdate { get; set; }
    }

    public class CorpoTransaction {
        public String documentType { get; set; }
        public String document { get; set; }
    }

    public void enviarEmail() {

        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.Id = oportunidade.Id;
        String remetente = ConfiguracaoEmpresaUtils.obterRemetente();

        List<OrgWideEmailAddress> emailRemetenteId = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :remetente];

        Id templateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'EmailDeSolicitacaoDeBiometria' LIMIT 1].Id;

        Messaging.SingleEmailMessage mensagem = new Messaging.SingleEmailMessage();
        mensagem.setTargetObjectId(oportunidade.ContactId);
        mensagem.setWhatId(oportunidade.Id);
        mensagem.setTemplateId(templateId);
        mensagem.setSaveAsActivity(true);

        if(emailRemetenteId.size() > 0){
            mensagem.setOrgWideEmailAddressId(emailRemetenteId[0].Id);
        }

        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mensagem});
            System.debug('E-mail enviado com sucesso!');
            oportunidadeParaAtualizar.StatusDaBiometriaFacial__c = OpportunityPickListsValues.ENVIADA;
            oportunidadeParaAtualizar.DataDeEnvioDoBioLink__c =  Datetime.now();
            oportunidadeParaAtualizar.ScoreBiometrico__c = OpportunityPickListsValues.RESULTADO_PENDENTE;

        } catch (Exception e) {

            this.log.excecaoSemSalvar(e);
            oportunidadeParaAtualizar.StatusDaBiometriaFacial__c = OpportunityPickListsValues.FALHA_NO_ENVIO;

        } finally{
            this.log.setContaId(oportunidade.AccountId);
            this.log.salvar();

            update oportunidadeParaAtualizar;
        }
    }
}