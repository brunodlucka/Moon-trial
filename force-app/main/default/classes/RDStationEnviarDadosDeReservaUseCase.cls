public class RDStationEnviarDadosDeReservaUseCase {

    List<Resgate__c> resgatesCriados = new List<Resgate__c>();

    public RDStationEnviarDadosDeReservaUseCase(List<Resgate__c> resgatesCriados) {
        this.resgatesCriados = resgatesCriados;
    }

    public void executar() {

        Id recordTypeId = [
            SELECT Id 
            FROM RecordType 
            WHERE Name =: ResgatePickListsValues.RESERVA_CLUBE_MONTREAL
        ][0].Id;

        Set<Id> resgatesDeReserva = new Set<Id>();

        for (Resgate__c resgateCriado : resgatesCriados) {
            if (resgateCriado.RecordTypeId == recordTypeId && resgateCriado.Status__c == ResgatePickListsValues.CONFIRMADO) {
                resgatesDeReserva.add(resgateCriado.Id);
            } else {
                continue;
            }
        }

        if (resgatesDeReserva.size() > 0) {
            enviarDadosDeReserva(resgatesDeReserva);
        }
    }

    @future(callout=true)
    public static void enviarDadosDeReserva(Set<Id> resgatesDeReserva) {

        Log log = new Log();

        try {            
            List<Resgate__c> resgatesParaEnvio = [
                SELECT 
                    Id,
                    Check_in__c,
                    Check_out__c,
                    Conta__r.Id,
                    Conta__r.Name,
                    Conta__r.Email__c,
                    Conta__r.Celular__c,
<<<<<<< HEAD
=======
                    Conta__r.Dados_Enviados_ao_RD_Station__c,
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    Administracao_Hotelaria__r.Hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c
                FROM Resgate__c
                WHERE Id IN: resgatesDeReserva
            ];
    
            for (Resgate__c resgateParaEnvio : resgatesParaEnvio) {
<<<<<<< HEAD
                montarRequisicao(resgateParaEnvio, log);
=======
                if (!resgateParaEnvio.Conta__r.Dados_Enviados_ao_RD_Station__c) {
                    montarRequisicao(resgateParaEnvio, log);                    
                }
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            }
        } catch (Exception e) {
            log.excecaoSemSalvar(e);
        } finally {
            log.salvar();
        }

    }

    public static void montarRequisicao(Resgate__c resgateParaEnvio, Log log) {
        
        String token = RDStationCacheTokenManager.getValidToken();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        HttpRestBuilder montador = new HttpRestBuilder();

        String corpoRequisicao = montarCorpoDaRequisicao(resgateParaEnvio);

        String endPoint = Request_Parameters__c.getInstance('EnviarDadosDeReservaRDStation')?.Endpoint__c + resgateParaEnvio.Conta__r.Email__c;

        montador.setCustomSettings('EnviarDadosDeReservaRDStation')
                .setHeader(cabecalhos)
                .setBody(corpoRequisicao)
                .setEndpoint(endPoint);

        HttpResponse resposta = montador.send();

        log.add(
            resgateParaEnvio.Conta__r.Id, 
            resgateParaEnvio.Id, 
            LogTipo.ENVIAR_DADOS_DE_RESERVA_RD_STATION, 
            montador.getHttpRequest().getBody(), 
            resposta.getBody()
        );
<<<<<<< HEAD
=======

        atualizarInformacaoDaConta(resgateParaEnvio.Conta__r.Id);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    public static String montarCorpoDaRequisicao(Resgate__c resgateParaEnvio) {

        RDStationEnviarDadosDeReservaUseCase.DadosDeReserva dadosDeReserva =  new RDStationEnviarDadosDeReservaUseCase.DadosDeReserva();
        dadosDeReserva.cf_nome_da_conta = resgateParaEnvio.Conta__r.Name;
        dadosDeReserva.cf_nome_do_hotel = resgateParaEnvio.Administracao_Hotelaria__r.Hotel_Omnibees__c;
        dadosDeReserva.cf_cidade_do_hotel = resgateParaEnvio.Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c;
        dadosDeReserva.cf_data_de_ida = resgateParaEnvio.Check_in__c.format();
        dadosDeReserva.cf_data_de_volta = resgateParaEnvio.Check_out__c.format();
        dadosDeReserva.personal_phone = resgateParaEnvio.Conta__r.Celular__c;
        
        return JSON.serialize(dadosDeReserva);
    }

<<<<<<< HEAD
=======
    public static void atualizarInformacaoDaConta(Id contaId) {

        AccountRepository accountRepo = new AccountRepository();

        Account contaParaAtualizar = accountRepo.obterPorId(contaId);

        contaParaAtualizar.Dados_Enviados_ao_RD_Station__c = true;

        accountRepo.atualizar(contaParaAtualizar);
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public class DadosDeReserva {

        public String cf_nome_da_conta { get; set; }
        public String cf_nome_do_hotel { get; set; }
        public String cf_cidade_do_hotel { get; set; }
        public String cf_data_de_ida { get; set; }
        public String cf_data_de_volta { get; set; }
        public String personal_phone { get; set; }
    }
}