public class SinonimoRepository extends AbstractRepository {

    public override object cadastrar(SObject Obj) {
        Database.insert(Obj, getDMLOptions());
        return obj;
    }

    public override object cadastrar(List<SObject> Objs) {
        Database.insert(Objs, getDMLOptions());
        return objs;
    }

    public override object atualizar(SObject Obj) {
        Database.update(Obj, getDMLOptions());
        return obj;
    }

    public override void atualizar(List<SObject> Objs) {
        Database.update(Objs, getDMLOptions());
        update objs;
    }

    private Database.DMLOptions getDMLOptions() {
        Database.DMLOptions opt = new Database.DMLOptions();
        opt.allowFieldTruncation = true;
        return opt;
    }

    public List<Sinonimo__c> obterPor(List<Id> administracaoHotelariaIds) {
        return [SELECT Id,
                        Name,
                        Administracao_Hotelaria__c,
                        Sinonimo_principal__c
                    FROM Sinonimo__c 
                    WHERE Administracao_Hotelaria__c IN: administracaoHotelariaIds];
    }

    public List<Sinonimo__c> obterSinonimosPrincipaisPor(List<Id> administracaoHotelariaIds) {
        return [SELECT Id,
                        Name,
                        Administracao_Hotelaria__c,
                        Sinonimo_principal__c
                    FROM Sinonimo__c 
                    WHERE Administracao_Hotelaria__c IN: administracaoHotelariaIds
                    AND Sinonimo_principal__c = true];
    }

    public List<Sinonimo__c> obterSinonimosPrincipaisPor(String nome) {
        String sinonimo = '%'+nome+'%';
        System.Debug('sinonimo>>>'+sinonimo);
        return [SELECT Id,
                    Name,
                    Nome_padrao__c,
                    Administracao_Hotelaria__c,
                    Administracao_Hotelaria__r.Cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Ativo__c,
                    Administracao_Hotelaria__r.Estado_Omnibees__c,
                    Administracao_Hotelaria__r.Pais_Omnibees__c,
                    Administracao_Hotelaria__r.Hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Id_da_cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Id_do_estado_Omnibees__c,
                    Administracao_Hotelaria__r.Id_do_pais_Omnibees__c,
                    Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Id_do_estado_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Id_do_pais_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Bairro__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Estado_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_do_estado_Omnibees__c,
                    Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_do_pais_Omnibees__c,
                    Administracao_Hotelaria__r.RecordType.DeveloperName,
                    Administracao_Hotelaria__r.RecordType.Name,
                    Administracao_Hotelaria__r.RecordTypeId
                    FROM Sinonimo__c
                    WHERE Name like :sinonimo AND Administracao_Hotelaria__r.Ativo__c = true
                    ORDER BY Administracao_Hotelaria__r.RecordType.Name];
    }
}