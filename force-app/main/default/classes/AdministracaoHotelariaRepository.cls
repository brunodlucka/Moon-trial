public class AdministracaoHotelariaRepository extends AbstractRepository {

    class AdministracaoHotelariaRepositoryException extends Exception {}

    public List<Administracao_Hotelaria__c> obterComSinonimos (List<Id> idsDeAdministracaoHotelaria) {
        return [
            SELECT Id,
                RecordTypeId,
                Hotel_Omnibees__c,
                Cidade_Omnibees__c,
                (SELECT Id FROM Sinonimos__r)
            FROM Administracao_Hotelaria__c
            WHERE Id IN :idsDeAdministracaoHotelaria
        ];
    }

    public List<Administracao_Hotelaria__c> obterPorCodigosDosHoteis(List<String> codigosDosHoteis) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                Id_do_Hotel_Omnibees__c,
                Descricao_do_hotel_Omnibees__c,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Sigla_do_estado_Omnibees__c,
                Amenidades__c, 
                (SELECT Id, DataDeInicio__c, DataFim__c FROM Visitas_tecnicas__r WHERE recordTypeId = :ItensHotelariaTipoDeRegistro.CONGELAMENTO_VENDAS AND DataFim__c >= TODAY AND Ativo__c = true)
            FROM Administracao_Hotelaria__c
            WHERE Id_do_hotel_Omnibees__c IN: codigosDosHoteis
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public Administracao_Hotelaria__c obterPorCodigoDoHotel (Integer codigoDoHotel) {
        String codigoDoHotelComoString = String.valueOf(codigoDoHotel);

        return [
            SELECT Id FROM Administracao_Hotelaria__c
            WHERE Id_do_hotel_Omnibees__c = :codigoDoHotelComoString
              AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public List<Administracao_Hotelaria__c> obterPaisesAtivos () {
        return [
            SELECT Id, Id_do_Pais_Omnibees__c, Pais_Omnibees__c, Id_do_Estado_Omnibees__c, Estado_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.PAISES
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisParaAtualizarBairro () {
        return [
            SELECT Id, AtualizarBairro__c, CEPNormalizado__c, Localizacao__c, 
                   Localizacao__r.Cidade_Omnibees__c, Localizacao__r.Estado_Omnibees__c, Localizacao__r.Pais_Omnibees__c,
                   Localizacao__r.Localizacao__r.Cidade_Omnibees__c, Localizacao__r.Localizacao__r.Estado_Omnibees__c, Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                   Localizacao__r.RecordType.DeveloperName, Localizacao__r.Localizacao__c, 
                   Localizacao__r.Localizacao__r.RecordType.DeveloperName
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
               AND AtualizarBairro__c = true
               AND BairroNaoEncontradoViaCEP__c = false
               LIMIT 100
        ];
    }

    public List<Administracao_Hotelaria__c> obterBairrosPorChave (List<String> chaves) {
        return [
            SELECT Id, BairroCidade__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.BAIRROS
               AND BairroCidade__c in :chaves
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisAtivosAtualizarSAP () {
        return [
            SELECT  Id,
                    Id_do_Pais_Omnibees__c,
                    Pais_Omnibees__c,
                    Id_do_Estado_Omnibees__c,
                    Estado_Omnibees__c,
                    Registro_inserido_SAP__c ,
                    Name,
                    Hotel_Omnibees__c,
                    Nome_padrao__c,
                    Id_do_hotel_Omnibees__c,
                    Endereco_do_hotel_Omnibees__c,
                    CEP_hotel_Omnibees__c,
                    Cidade_Omnibees__c,
                    Sigla_do_estado_Omnibees__c,
                    Telefone_contato_1__c,
                    Telefone_contato_2__c,
                    Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                    Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c,
                    Localizacao__r.Cidade_Omnibees__c,
                    Email_hotel_Omnibees__c,
                    CardCodeSAPFormula__c,
                    Localizacao__r.Pais_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
               AND Localizacao__r.Ativo__c = true
               AND Pendente_sincronizacao_SAP__c = true
        ];
    }

    public List<Administracao_Hotelaria__c> obterTodosHoteis () {
        return [
            SELECT  Id,
                    Id_do_hotel_Omnibees__c,
                    Email_hotel_Omnibees__c,
                    Rede_do_hotel_Omnibees__c,
                    Amenidades__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public List<Administracao_Hotelaria__c> obterEstadosAtivos () {
        return [
            SELECT Id, Id_do_Pais_Omnibees__c, Pais_Omnibees__c, Id_do_Estado_Omnibees__c, Estado_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.ESTADOS
               AND Localizacao__r.Ativo__c = true
        ];
    }

    public List<Administracao_Hotelaria__c> obterEstados () {
        return [
            SELECT Id, Id_do_Pais_Omnibees__c, Pais_Omnibees__c, Id_do_Estado_Omnibees__c, Estado_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.ESTADOS
             AND Localizacao__r.Ativo__c = true

        ];
    }

    public List<Administracao_Hotelaria__c> obterCidadesAtivasPorEstado () {
        return [
            SELECT Id, Id_do_Pais_Omnibees__c, Pais_Omnibees__c, Id_do_Estado_Omnibees__c, Estado_Omnibees__c, Id_da_cidade_Omnibees__c ,Cidade_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.CIDADES
               AND Localizacao__r.Ativo__c = true
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisAtivosPorCidades () {
        return [
            SELECT Id,
                    Name,
                    Localizacao__r.Localizacao__r.Localizacao__r.Id_do_Pais_Omnibees__c,
                    Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                    Localizacao__r.Localizacao__r.Id_do_Estado_Omnibees__c,
                    Localizacao__r.Localizacao__r.Estado_Omnibees__c,
                    Localizacao__r.Id_da_cidade_Omnibees__c,
                    Localizacao__r.Cidade_Omnibees__c,
                    Id_do_hotel_Omnibees__c,
                    Hotel_Omnibees__c,
                    Descricao_do_hotel_Omnibees__c,
                    Resetar_desc_na_proxima_sincronizacao__c,
                    Telefone_contato_1__c,
                    Telefone_contato_2__c,
                    Endereco_do_hotel_Omnibees__c,
                    CEP_hotel_Omnibees__c
              FROM Administracao_Hotelaria__c
             WHERE Ativo__c = true
               AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
               AND Localizacao__r.Ativo__c = true
        ];
    }

    public List<Administracao_Hotelaria__c> obterTodosOsHoteisAtivos() {
        return [
            SELECT Id,
                    Hotel_Omnibees__c,
                    Id_do_hotel_Omnibees__c,
                    Amenidades__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND Localizacao__r.Ativo__c = true
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisAtivosPeloCodigoDaCidade(String codigoDaCidade) {
        return [
            SELECT Id,
                    Hotel_Omnibees__c,
                    Id_do_hotel_Omnibees__c,
                    Amenidades__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND Localizacao__r.Ativo__c = true
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND (
                Localizacao__r.Id_da_cidade_Omnibees__c =: codigoDaCidade 
                OR 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c =: codigoDaCidade)
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisAtivosPeloCodigoDoHotel(String codigoDoHotel) {
        return [
            SELECT Id,
                    Hotel_Omnibees__c,
                    Id_do_hotel_Omnibees__c,
                    Amenidades__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND Localizacao__r.Ativo__c = true
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND Id_do_hotel_Omnibees__c =: codigoDoHotel
        ];
    }

    public List<Administracao_Hotelaria__c> obterDadosDeDestinoPeloCodigoDoHotel(String codigoDoHotel) {
        return [
            SELECT Id,
                    Hotel_Omnibees__c,
                    Localizacao__r.RecordType.DeveloperName, 
                    Localizacao__r.Id_da_cidade_Omnibees__c,
                    Localizacao__r.Id_do_estado_Omnibees__c,
                    Localizacao__r.Id_do_pais_Omnibees__c, 
                    Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                    Localizacao__r.Localizacao__r.Id_do_estado_Omnibees__c,
                    Localizacao__r.Localizacao__r.Id_do_pais_Omnibees__c
            FROM Administracao_Hotelaria__c
            WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND Id_do_hotel_Omnibees__c =: codigoDoHotel
        ];
    }

    public List<Administracao_Hotelaria__c> obterPorCodigosDosHoteisAtivos(List<String> codigosDosHoteis) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c
            FROM Administracao_Hotelaria__c
            WHERE Id_do_hotel_Omnibees__c IN: codigosDosHoteis
            AND Ativo__c = true
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public List<Administracao_Hotelaria__c> obterHotelPorId(String idHotel) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                HotelPetFriendly__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c,
                URLsDeImagens__c,
                Amenidades__c,
                Descricao_do_hotel_Omnibees__c,
                Geolocalizacao__Latitude__s, 
                Geolocalizacao__Longitude__s,
                HotelDestaque__c, 
                MontrealIndica__c,
                Endereco_do_hotel_Omnibees__c,
                Localizacao__r.Id,
                Localizacao__r.Localizacao__r.Id,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.RecordType.DeveloperName,
                Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Pais_Omnibees__c, 
                Localizacao__r.Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Id_da_cidade_Omnibees__c, 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Novo_Hotel__c
            FROM Administracao_Hotelaria__c
            WHERE Id = :idHotel
            AND Ativo__c = true
            AND RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisPorIdDoBairro(String idBairro) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                HotelPetFriendly__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c,
                URLsDeImagens__c,
                Amenidades__c,
                Descricao_do_hotel_Omnibees__c,
                Geolocalizacao__Latitude__s, 
                Geolocalizacao__Longitude__s,
                HotelDestaque__c, 
                MontrealIndica__c,
                Endereco_do_hotel_Omnibees__c,
                Localizacao__r.Id,
                Localizacao__r.Localizacao__r.Id,
                Localizacao__r.RecordType.DeveloperName,
                Localizacao__r.Nome_padrao__c,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Pais_Omnibees__c, 
                Localizacao__r.Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Id_da_cidade_Omnibees__c, 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Novo_Hotel__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.BAIRROS
            AND Localizacao__r.Id = :idBairro
            ORDER BY HotelDestaque__c DESC
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisPorIdDaCidade(String idCidade) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                HotelPetFriendly__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c,
                URLsDeImagens__c,
                Amenidades__c,
                Descricao_do_hotel_Omnibees__c,
                Geolocalizacao__Latitude__s, 
                Geolocalizacao__Longitude__s,
                HotelDestaque__c, 
                MontrealIndica__c,
                Endereco_do_hotel_Omnibees__c,
                Localizacao__r.Id,
                Localizacao__r.Localizacao__r.Id,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.RecordType.DeveloperName,
                Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Pais_Omnibees__c, 
                Localizacao__r.Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Id_da_cidade_Omnibees__c, 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Novo_Hotel__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND (
                (Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.CIDADES
                AND Localizacao__r.Id = :idCidade) 
                OR 
                (Localizacao__r.Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.CIDADES
                AND Localizacao__r.Localizacao__r.Id = :idCidade))
            ORDER BY HotelDestaque__c DESC
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisPorIdDoEstado(String idEstado) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                HotelPetFriendly__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c,
                URLsDeImagens__c,
                Amenidades__c,
                Descricao_do_hotel_Omnibees__c,
                Geolocalizacao__Latitude__s, 
                Geolocalizacao__Longitude__s,
                HotelDestaque__c, 
                MontrealIndica__c,
                Endereco_do_hotel_Omnibees__c,
                Localizacao__r.Id,
                Localizacao__r.Localizacao__r.Id,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.RecordType.DeveloperName,
                Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Pais_Omnibees__c, 
                Localizacao__r.Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Id_da_cidade_Omnibees__c, 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND (
                (Localizacao__r.Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.ESTADOS
                AND Localizacao__r.Localizacao__r.Id = :idEstado) 
                OR 
                (Localizacao__r.Localizacao__r.Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.ESTADOS
                AND Localizacao__r.Localizacao__r.Localizacao__r.Id = :idEstado))
        ];
    }

    public List<Administracao_Hotelaria__c> obterHoteisPorIdDoPais(String idPais) {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                HotelPetFriendly__c,
                Id_do_Hotel_Omnibees__c,
                Ativo__c,
                URLsDeImagens__c,
                Amenidades__c,
                Descricao_do_hotel_Omnibees__c,
                Geolocalizacao__Latitude__s, 
                Geolocalizacao__Longitude__s,
                HotelDestaque__c, 
                MontrealIndica__c,
                Endereco_do_hotel_Omnibees__c,
                Localizacao__r.Id,
                Localizacao__r.Localizacao__r.Id,
                Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Cidade_Omnibees__c,
                Localizacao__r.RecordType.DeveloperName,
                Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Pais_Omnibees__c, 
                Localizacao__r.Localizacao__r.Nome_padrao__c, 
                Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c, 
                Localizacao__r.Localizacao__r.Pais_Omnibees__c,
                Localizacao__r.Id_da_cidade_Omnibees__c, 
                Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c,
                Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c
            FROM Administracao_Hotelaria__c
            WHERE Ativo__c = true
            AND RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS
            AND (
                (Localizacao__r.Localizacao__r.Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.PAISES
                AND Localizacao__r.Localizacao__r.Localizacao__r.Id = :idPais) 
                OR 
                (Localizacao__r.Localizacao__r.Localizacao__r.Localizacao__r.RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.PAISES
                AND Localizacao__r.Localizacao__r.Localizacao__r.Localizacao__r.Id = :idPais))
        ];
    }

    public Map<String,Administracao_Hotelaria__c> obterPaisesEmMapa() {
        List<Administracao_Hotelaria__c> listaPaises = [SELECT Id, Pais_Omnibees__c, Codigo_da_moeda_corrente__c, Id_do_pais_Omnibees__c FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Paises'];
        Map<String, Administracao_Hotelaria__c> mapaPaises = new Map<String, Administracao_Hotelaria__c>();

        for(Administracao_Hotelaria__c pais : listaPaises) {
            mapaPaises.put(pais.Id_do_pais_Omnibees__c, pais);
        }
        return mapaPaises;
    }

     //Kaiser - OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais [inicio]
     public void inserirOuAtualizarPorCodigoDoEstado (List<Administracao_Hotelaria__c> estados) {
        try {
            upsert estados; // Id_do_estado_Omnibees__c;
        } catch (Exception ex) {
            throw new AdministracaoHotelariaRepositoryException('Não foi possível inserir/atualizar os estados.', ex);
        }
    }
    //Kaiser - OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais [final]

    public void inserirOuAtualizarPorCodigoDaCidade (List<Administracao_Hotelaria__c> cidades) {
        try {
            //upsert cidades Id_da_cidade_Omnibees__c;
            List<Database.UpsertResult> results = Database.upsert(cidades, Administracao_Hotelaria__c.Fields.Id_da_cidade_Omnibees__c, false);
            logarErros(results);
        } catch (Exception ex) {
            throw new AdministracaoHotelariaRepositoryException('Não foi possível inserir/atualizar as cidades.', ex);
        }
    }

    public void inserirOuAtualizarPorCodigoDoHotel (List<Administracao_Hotelaria__c> hoteis) {
        try {
            //upsert hoteis Id_do_hotel_Omnibees__c;
            List<Database.UpsertResult> results = Database.upsert(hoteis, Administracao_Hotelaria__c.Fields.Id_do_hotel_Omnibees__c, false);
            logarErros(results);
        } catch (Exception ex) {
            throw new AdministracaoHotelariaRepositoryException('Não foi possível inserir/atualizar os hotéis.', ex);
        }
    }
}