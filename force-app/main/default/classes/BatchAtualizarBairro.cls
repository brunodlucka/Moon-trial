public without sharing class BatchAtualizarBairro implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    
    public class BatchAtualizarBairroException extends Exception {}

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this,50);
        }
    }

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        return new AdministracaoHotelariaRepository().obterHoteisParaAtualizarBairro();
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> hoteisLista){

        List<Administracao_Hotelaria__c> hoteisSemBairroCriado = new List<Administracao_Hotelaria__c>();
        List<Administracao_Hotelaria__c> hoteisParaAtualizar = new List<Administracao_Hotelaria__c>();
        List<Administracao_Hotelaria__c> bairrosParaCriar = new List<Administracao_Hotelaria__c>();
        Map<String, String> bairroCriado = new Map<String, String>();
        Map<String, Id> chaveMap = new Map<String, Id>();
        ViaCepCallOut viaCEP = new ViaCepCallOut();

        Map<String, String> chaveSemDuplicidadeMap = new Map<String, String>();
        Map<String,String> hotelChaveMap = new Map<String,String>();

        AdministracaoHotelariaRepository repository = new AdministracaoHotelariaRepository();
        
        for (Administracao_Hotelaria__c hotel : hoteisLista) {

            BuscaCepUseCase.Cep response = viaCEP.consultar(hotel.CEPNormalizado__c);

            if(!String.isBlank(response.bairro)){

                if (hotel.Localizacao__r.RecordType.DeveloperName == 'Cidades') {
                    hotelChaveMap.put(hotel.Id, response.bairro + '_' + hotel.Localizacao__r.Cidade_Omnibees__c);
                    chaveSemDuplicidadeMap.put(response.bairro + '_' + hotel.Localizacao__r.Cidade_Omnibees__c, 
                                               response.bairro + '_' + hotel.Localizacao__r.Cidade_Omnibees__c);
                }else {
                    hotelChaveMap.put(hotel.Id, response.bairro + '_' + hotel.Localizacao__r.Localizacao__r.Cidade_Omnibees__c);
                    chaveSemDuplicidadeMap.put(response.bairro + '_' + hotel.Localizacao__r.Localizacao__r.Cidade_Omnibees__c, 
                                               response.bairro + '_' + hotel.Localizacao__r.Localizacao__r.Cidade_Omnibees__c);
                }                
            }else {
                hotel.BairroNaoEncontradoViaCEP__c = true;
                hoteisParaAtualizar.add(hotel);
            }
        }

        List<Administracao_Hotelaria__c> bairrosExistentes = repository.obterBairrosPorChave(chaveSemDuplicidadeMap.values());

        if(bairrosExistentes.size() > 0){
            chaveMap = montarChaveMap(bairrosExistentes);
        }

        for (Administracao_Hotelaria__c hotel : hoteisLista) {

            if(hotelChaveMap.get(hotel.Id) == null) continue;
            
            if(chaveMap.get(hotelChaveMap.get(hotel.Id)) != null){

                hotel.Localizacao__c = chaveMap.get(hotelChaveMap.get(hotel.Id));
                hoteisParaAtualizar.add(hotel);

            }else {

                if(bairroCriado.get(hotelChaveMap.get(hotel.Id)) == null){

                    bairroCriado.put(hotelChaveMap.get(hotel.Id),hotelChaveMap.get(hotel.Id));
                    Administracao_Hotelaria__c novoBairro = criarBairro(hotelChaveMap.get(hotel.Id), hotel);

                    if(novoBairro != null) bairrosParaCriar.add(novoBairro);                    
                }
                hoteisSemBairroCriado.add(hotel);
            }
        }

        try {
            if(bairrosParaCriar.size() > 0) insert bairrosParaCriar;

            if(hoteisSemBairroCriado.size() > 0){

                chaveMap.clear();
                List<Administracao_Hotelaria__c> novosBairros = repository.obterBairrosPorChave(chaveSemDuplicidadeMap.values());
                chaveMap = montarChaveMap(novosBairros);

                for (Administracao_Hotelaria__c hotel : hoteisSemBairroCriado) {
                    if(chaveMap.get(hotelChaveMap.get(hotel.Id)) != null){
                        hotel.Localizacao__c = chaveMap.get(hotelChaveMap.get(hotel.Id));
                        hoteisParaAtualizar.add(hotel);
                    }
                }
            }
            if(hoteisParaAtualizar.size() > 0) update hoteisParaAtualizar;

        } catch (Exception ex) {
            throw new BatchAtualizarBairroException('Não foi possível inserir/atualizar os bairros.', ex);
        }
        
    }

    private Map<String, Id> montarChaveMap(List<Administracao_Hotelaria__c> bairros){

        Map<String, Id> chaveMap = new Map<String, Id>();
        for (Administracao_Hotelaria__c bairro : bairros) {
            chaveMap.put(bairro.BairroCidade__c, bairro.Id);
        }
        return chaveMap;
    }

    private Administracao_Hotelaria__c criarBairro(String chave, Administracao_Hotelaria__c hotel){

        Administracao_Hotelaria__c novoBairro = new Administracao_Hotelaria__c();
        novoBairro.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.BAIRROS;

        if (hotel.Localizacao__r.RecordType.DeveloperName == 'Cidades') {
            novoBairro.Localizacao__c = hotel.Localizacao__c;
        }else {
            novoBairro.Localizacao__c = hotel.Localizacao__r.Localizacao__c;
        }

        novoBairro.Bairro__c = chave.substringBefore('_');

        return novoBairro;
    }

    public void agendarBatchParaVinteMinutos() {

        Datetime dataAtual = Datetime.now();
        Datetime dataFutura = dataAtual.addMinutes(20);

        Integer offsetMillis = UserInfo.getTimezone().getOffset(dataFutura);
        Integer offsetSeconds = offsetMillis / 1000;

        Datetime dataFuturaUTC = dataFutura.addSeconds(-offsetSeconds);

        Integer dia     = dataFuturaUTC.day();
        Integer mes     = dataFuturaUTC.month();
        Integer ano     = dataFuturaUTC.year();
        Integer hora    = dataFuturaUTC.hour();
        Integer minuto  = dataFuturaUTC.minute();
        Integer segundo = dataFuturaUTC.second();

        String cronExp = String.format('{0} {1} {2} {3} {4} ? {5}', 
                            new String[]{segundo.toString(), minuto.toString(), hora.toString(), dia.toString(), mes.toString(), ano.toString()});

        String jobId = System.schedule('BatchAtualizarBairro', cronExp, new BatchAtualizarBairro());
    }

    public void finish(Database.BatchableContext bc) {
        List<Administracao_Hotelaria__c> hoteis = new AdministracaoHotelariaRepository().obterHoteisParaAtualizarBairro();
        if(hoteis.size() > 0){
            agendarBatchParaVinteMinutos();
        }
    }
}