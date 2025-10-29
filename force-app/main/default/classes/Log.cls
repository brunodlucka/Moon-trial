public class Log {
    private Log__c log;
    public List<Log__c> logs;

    public Log() {
        this.logs = new List<Log__c>();
    }

    public Log__c getLog()
    {
        return this.log;
    }

    public void add(Log__c log)
    {
        this.logs.add(log);
    }

    public void add(HttpRequest request, HttpResponse response, String tipo){
        this.log = new Log__c();
        setEndpoint(request.getEndpoint());
        setBody(request.getBody());
        setTipo(tipo);
        setResposta(response);
        setMetodo(request.getMethod());
        this.logs.add(this.log);
    }

    public void add(String tipo, String requestBody, String responseBody){
        this.log = new Log__c();
        setBody(requestBody);
        setTipo(tipo);
        setResposta(responseBody);
        this.logs.add(this.log);
    }

    public void adicionaLog(String tipo, String requestBody, String responseBody, String idCaso, String idConta){
        this.log = new Log__c();
        setBody(requestBody);
        setTipo(tipo);
        setResposta(responseBody);
        this.logs.add(this.log);
        setContaId(idConta);
        setCasoId(idCaso);
        salvar();
    }

    public void add(String tipo, String requestBody, Id quote, String responseBody){
        this.log = new Log__c();
        setBody(requestBody);
        setTipo(tipo);
        setCotacaoId(quote);
        setResposta(responseBody);
        this.logs.add(this.log);
    }

    public void add(Account conta, String tipo, String requestBody, String responseBody){
        this.log = new Log__c();
        setBody(requestBody);
        setTipo(tipo);
        setConta(conta);
        setResposta(responseBody);
        this.logs.add(this.log);
    }

    public void add(String contaId, String resgateId, String tipo, String requestBody, String responseBody){
        this.log = new Log__c();
        this.log.Conta__c = contaId;
        this.log.Resgate__c = resgateId;
        setBody(requestBody);
        setTipo(tipo);
        setResposta(responseBody);
        this.logs.add(this.log);
    }

    public void salvar() {
        if(this.logs.size() > 0) {
            Database.DMLOptions opt = new Database.DMLOptions();
            opt.allowFieldTruncation = true;
            Database.SaveResult[] lsr = Database.insert(this.logs, opt);

            for (Database.SaveResult sr : lsr) { 
                if (!sr.isSuccess()) {
                    for (Database.Error err : sr.getErrors()) {
                        System.debug('Ocorreu um erro ao inserir o registro de log >>>> ' + err.getMessage());
                    }
                }
            }

            this.logs.clear();
        }
    }

    public void setTipo(String tipo) {
        log.Tipo__c = tipo;
    }

    public void setConta(Account conta) {
        log.Conta__c = conta.Id;
    }

    public void setEndpoint(String endpoint) {
        log.Endpoint__c = endpoint;
    }

    public void setBody(String body) {
        log.Dados_Requisicao__c = body;
    }

    public void setMetodo(String metodo) {
        log.Metodo__c = metodo;
    }

    public void setResposta(HttpResponse response) {
        if(response != null) {
            if(response.getStatusCode() != null)
                log.Codigo_Resposta__c = String.valueOf(response.getStatusCode());

            log.Dados_Resposta__c = response.getBody();
        }
    }

    public void setResposta(String response) {
        log.Dados_Resposta__c = response;
    }

    public void setCotacao(Id quoteId) {
        for(Log__c log : logs) {
            log.Cotacao__c = quoteId;
        }
    }

    public void setContaId(Id idConta) {
        for(Log__c log : logs) {
            log.Conta__c = idConta;
        }
    }

    private void setCotacaoId(Id quote) {
        log.Cotacao__c = quote;
    }

    public void setResgateId(Id resgateId) {
        if (log != null) { log.Resgate__c = resgateId; } 

        for (Log__c itemLog : logs) {
            if (itemLog.Resgate__c == null) {
                itemLog.Resgate__c = resgateId;
            }
        }
    }

    public void setCasoId (Id casoId) {
        for (Log__c log : logs) {
            log.Caso__c = casoId;
        }
    }

    public void excecao(Exception ex) {
        this.log = new Log__c();
        setTipo(LogTipo.EXCECAO);

        if(ex != null) {
            log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
        }
        this.logs.add(this.log);
        salvar();
    }

    public void excecao(Exception ex, Account conta) {
        this.log = new Log__c();
        setTipo(LogTipo.EXCECAO);

        if(ex != null) {
            log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
            log.Conta__c = conta.Id;
        }

        this.logs.add(this.log);
        salvar();
    }

    public void excecao(Exception ex, SBQQ__Subscription__c assinatura) {
        this.log = new Log__c();
        setTipo(LogTipo.EXCECAO);

        if(ex != null) {
            log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
            log.Assinatura__c = assinatura.id;
        }
        this.logs.add(this.log);
        salvar();
    }

    public void excecaoSemSalvar (Exception ex) {
        this.log = new Log__c();

        log.Tipo__c = LogTipo.EXCECAO;
        log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();

        this.logs.add(this.log);
    }

    public void excecao(Exception ex, SBQQ__Quote__c quote) {
        this.log = new Log__c();
        setTipo(LogTipo.EXCECAO);
        this.log.Cotacao__c = quote.Id;
        if(ex != null) {
            log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
        }
        this.logs.add(this.log);
        salvar();
    }

    public void excecao(Exception ex, Resgate__c resgate) {
        this.log = new Log__c();
        setTipo(LogTipo.EXCECAO);
        this.log.Resgate__c = resgate?.Id;
        if(ex != null) {
            log.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
        }
        this.logs.add(this.log);
        salvar();
    }

    public void execucaoAgendada(String classe, SObjectRepository.CustomSaveResult resultado) {
        String listaCertaFormatadaParaLog = 'Ids de Contratos de Renovacao que foram Renovados pelo CriarContratosFilhosScheduler:\n';
        String listaErradaFormatadaParaLog = 'Ids de Contratos de Renovacao que deram errado ao passar pelo CriarContratosFilhosScheduler:\n';

        for(String cc : resultado.idsSucesso) { listaCertaFormatadaParaLog = listaCertaFormatadaParaLog+'\n' + cc; }
        for(String ce : resultado.idsFalha) { listaErradaFormatadaParaLog = listaErradaFormatadaParaLog+'\n' + ce; }

        this.log = new Log__c();
        log.Informacoes_Complementares__c = listaCertaFormatadaParaLog
                                + '\n' + '\n' 
                                + listaErradaFormatadaParaLog;
        log.tipo__c = LogTipo.TAREFAS_AGENDADAS;
        log.classe__c = classe;
        this.logs.add(this.log);
        salvar();
    }

    public void voucherNaoEnviado(ResgateWrapper resgate, Exception ex) {
        String mensagem = 'Ocorreu um erro ao enviar o vocher da reserva.';
        mensagem += '\n';
        mensagem += 'Id do resgate: ' + resgate.obterIdDoResgate();
        mensagem += '\n';
        mensagem += 'Número da reserva: ' + resgate.obterNumeroDaReserva();

        if(ex != null) {
            mensagem += '\n';
            mensagem += 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
        }

        this.log = new Log__c();
        this.log.Excecao__c = mensagem;
        this.log.Resgate__c = resgate.obterIdDoResgate();
        this.log.Tipo__c = LogTipo.ERRO_AO_ENVIAR_EMAIL;

        this.logs.add(this.log);
    }

    public void logBiometria(String dados) {
        this.log = new Log__c();
        this.log.Tipo__c = LogTipo.BIOMETRIA_CLEAR_SALE;
        this.log.Dados_Requisicao__c = dados;

        this.logs.add(this.log);
    }
}