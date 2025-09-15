public class RDStationEnviarEventosUseCase {

    public Map<Id, Opportunity> mapaDeOportunidadesAntigas;
    public List<Opportunity> listaDeOportunidadesNovas;

    public RDStationEnviarEventosUseCase(Map<Id, Opportunity> mapaDeOportunidadesAntigas, List<Opportunity> listaDeOportunidadesNovas) {
        this.mapaDeOportunidadesAntigas = mapaDeOportunidadesAntigas;
        this.listaDeOportunidadesNovas = listaDeOportunidadesNovas;
    }

    public void executar() {

        Set<Id> oportunidadesParaEnvioIds = new Set<Id>();

        for (Opportunity oportunidadeNova : listaDeOportunidadesNovas) {
            if (atendeAosCriteriosDeExecucao(oportunidadeNova)) {
                oportunidadesParaEnvioIds.add(oportunidadeNova.Id);
            }
        }

        if (oportunidadesParaEnvioIds.size() > 0) {
            enviarEventos(oportunidadesParaEnvioIds);
        }
    }

    private Boolean atendeAosCriteriosDeExecucao(Opportunity oportunidadeNova) {

        Opportunity oportunidadeAntiga = mapaDeOportunidadesAntigas.get(oportunidadeNova.Id);

        if (
            oportunidadeAntiga.StageName == OpportunityPickListsValues.AGUARDANDO_ACEITE &&
            oportunidadeNova.StageName == OpportunityPickListsValues.OPORTUNIDADE_NOVA &&
            oportunidadeAntiga.Origem_da_Oportunidade__c == OpportunityPickListsValues.SITE &&
            oportunidadeNova.Origem_da_Oportunidade__c == OpportunityPickListsValues.ABANDONO_DE_CARRINHO
        ) {
           return true; 
        }

        return false;
    }

    @future(callout=true)
    public static void enviarEventos(Set<Id> oportunidadesParaEnvioIds) {

        Log log = new Log();

        try {            
            List<Opportunity> oportunidadesParaEnvio = [
                SELECT 
                    Id,
                    Email__c,
                    AccountId
                FROM Opportunity
                WHERE Id IN: oportunidadesParaEnvioIds
            ];
    
            for (Opportunity oportunidadeParaEnvio : oportunidadesParaEnvio) {
                montarRequisicao(oportunidadeParaEnvio, log);
            }
        } catch (Exception e) {
            log.excecaoSemSalvar(e);
        } finally {
            log.salvar();
        }

    }

    public static void montarRequisicao(Opportunity oportunidadeParaEnvio, Log log) {
        
        String token = RDStationCacheTokenManager.getValidToken();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        HttpRestBuilder montador = new HttpRestBuilder();

        String corpoRequisicao = montarCorpoDaRequisicao(oportunidadeParaEnvio);

        montador.setCustomSettings('EnviarEventosRDStation')
                .setHeader(cabecalhos)
                .setBody(corpoRequisicao);

        HttpResponse resposta = montador.send();

        log.add( 
            LogTipo.ENVIAR_EVENTOS_RD_STATION, 
            montador.getHttpRequest().getBody(), 
            resposta.getBody()
        );
    }

    public static String montarCorpoDaRequisicao(Opportunity oportunidadeParaEnvio) {

        Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;

        RDStationEnviarEventosUseCase.DadosDeEvento dadosDeEvento = new RDStationEnviarEventosUseCase.DadosDeEvento();
        dadosDeEvento.event_type = 'CONVERSION';
        dadosDeEvento.event_family = 'CDP';

        dadosDeEvento.payload.conversion_identifier = isSandbox == false ? 'Carrinho_Site_Passo_3' : 'HML_Carrinho_Site_Passo_3';
        dadosDeEvento.payload.email = oportunidadeParaEnvio.Email__c;
        
        return JSON.serialize(dadosDeEvento);
    }

    public class DadosDeEvento {

        public String event_type;
        public String event_family;

        public Payload payload = new Payload();
    }

    public class Payload {
        public String conversion_identifier { get; set; }
        public String email { get; set; }
    }
}