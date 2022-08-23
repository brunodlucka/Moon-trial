public class SinonimoValidation {

    public static final String MSG_ERRO = System.Label.msgNecessarioAoMenosUmSinonimoParaCadaCidade;
    public static final String MSG_ERRO2 = 'Não é permitido criar um segundo sinônimo principal';
    SinonimoRepository sinonimoRepo;

    public SinonimoValidation() {
        this.sinonimoRepo = new SinonimoRepository();
    }

    public void bloquearExclusaoDeTodosSinonimosDeUmaAdmHotelaria(List<Sinonimo__c> oldRecordList) {
        List<Sinonimo__c> sinonimos = this.sinonimoRepo.obterPor(obterAdministracaoHotelariaIds(oldRecordList));
        Map<Id, List<Sinonimo__c>> sinonimosPorAdmHotelariaIdMap = preencherMapaDeSinonimosPorAdmHotelariaId(sinonimos);

        for(Sinonimo__c sinonimoADeletar : oldRecordList) {
            Integer qtdSinonimos = sinonimosPorAdmHotelariaIdMap.get(sinonimoADeletar.Administracao_Hotelaria__c).size();

            if(qtdSinonimos == 1) {
                sinonimoADeletar.addError(MSG_ERRO);
            }
        }
    }

    public void validarDuplicidadeDeSinonimoPrincipal(List<Sinonimo__c> newRecordList) {
        List<Sinonimo__c> sinonimosPrincipais = this.sinonimoRepo.obterSinonimosPrincipaisPor(obterAdministracaoHotelariaIds(newRecordList));
        if(sinonimosPrincipais.isEmpty()) {
            return;
        }

        Map<Id, List<Sinonimo__c>> sinonimosPrincipaisPorAdmHotelariaIdMap = preencherMapaDeSinonimosPorAdmHotelariaId(sinonimosPrincipais);

        for(Sinonimo__c sinonimoACriar : newRecordList) {
            if(!isPrincipal(sinonimoACriar)) {
                continue;
            }
            Integer qtdSinonimosPrincipais = sinonimosPrincipaisPorAdmHotelariaIdMap.get(sinonimoACriar.Administracao_Hotelaria__c).size();
            if(qtdSinonimosPrincipais > 0) {
                sinonimoACriar.addError(MSG_ERRO2);
            }
        }
    }

    private Boolean isPrincipal(Sinonimo__c sinonimo) {return sinonimo.Sinonimo_principal__c;}

    private List<Id> obterAdministracaoHotelariaIds(List<Sinonimo__c> sinonimos) {
        List<Id> administracaoHotelariaIds = new List<Id>();
        for(Sinonimo__c sinonimo : sinonimos) {
            administracaoHotelariaIds.add(sinonimo.Administracao_Hotelaria__c);
        }

        return administracaoHotelariaIds;
    }

    private Map<Id, List<Sinonimo__c>> preencherMapaDeSinonimosPorAdmHotelariaId(List<Sinonimo__c> sinonimos) {
        Map<Id, List<Sinonimo__c>> sinonimosPorAdmHotelariaIdMap = new Map<Id, List<Sinonimo__c>>();

        for(Sinonimo__c sinonimo : sinonimos) {
            Id admHotelariaId = sinonimo.Administracao_Hotelaria__c;

            if(sinonimosPorAdmHotelariaIdMap.containsKey(admHotelariaId)) {
                sinonimosPorAdmHotelariaIdMap.get(admHotelariaId).add(sinonimo);
            }
            else {
                sinonimosPorAdmHotelariaIdMap.put(admHotelariaId, new List<Sinonimo__c>{sinonimo});
            }
        }

        return sinonimosPorAdmHotelariaIdMap;
    }
}