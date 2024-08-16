public class ResgateMinhasReservasUseCase {
	private ResgateRepository resgateRepository;
    private String ordenacaoELimitacaoDeQuantidade;
    private String validacaoParaTerHotel;

    public ResgateMinhasReservasUseCase() {
        this.resgateRepository = new ResgateRepository();
        this.validacaoParaTerHotel = 'Administracao_Hotelaria__c <> \'\'';
        this.ordenacaoELimitacaoDeQuantidade = ' ORDER BY CreatedDate DESC LIMIT 10'; // Verificar necessidade de parametrização
    }
    
    public List<Resgate__c> minhasReservas(String numeroDaReserva, String statusDaReserva, String dataInicio, String dataFim, String AccountId) {
        String stringToWhere = '';
        List<String> campos = obterCamposParaQuery();

        // retornar quando não ter filtro (Inicio ou excluir filtros)
        if(String.isBlank(numeroDaReserva) &&
           String.isBlank(statusDaReserva) &&
           String.isBlank(dataInicio) &&
           String.isBlank(dataFim)) {
            stringToWhere = whereDefault(AccountId);

           return resgateRepository.obterPorQueryDinamica(campos, stringToWhere);
        }

        stringToWhere = adicionaFiltrosAoWhereDefault(numeroDaReserva, statusDaReserva, dataInicio, dataFim, AccountId);

        return resgateRepository.obterPorQueryDinamica(campos, stringToWhere);
    }
    
    private String whereDefault(String AccountId) {
        String whereSemCamposDeFiltro = 'Conta__c =\''+string.escapeSingleQuotes(AccountId) + '\'';
        String statusCondicionalDoRecordType = '(Status__c = \'Utilizado\' OR Status__c = \'Confirmado\' OR Status__c =\'Cancelado\')';
        
        return whereSemCamposDeFiltro += ' AND '+statusCondicionalDoRecordType+' AND '+this.validacaoParaTerHotel+this.ordenacaoELimitacaoDeQuantidade;
    }

    private String adicionaFiltrosAoWhereDefault(String numeroDaReserva, String statusDaReserva, String dataInicio, String dataFim, String AccountId) {
        String whereComCamposDeFiltro = 'Conta__c =\''+string.escapeSingleQuotes(AccountId) + '\'';

        // Adicionar filtro Numero da reserva
        if(!String.isBlank(numeroDaReserva)) {
            whereComCamposDeFiltro += ' AND Numero_da_reserva__c LIKE \'%'+string.escapeSingleQuotes(numeroDaReserva) + '%\'';
        }
        
        // Adicionar filtro Status da reserva
        if(!String.isBlank(statusDaReserva)) { 
            whereComCamposDeFiltro += ' AND Status__c =\''+string.escapeSingleQuotes(statusDaReserva) + '\'';
        }
        
        // Adicionar filtro Range Datas
        
        if(!String.isBlank(dataInicio) && String.isBlank(dataFim)) {
            whereComCamposDeFiltro += ' AND DAY_ONLY(Check_in__c) >= '+dataInicio;
        } else if (!String.isBlank(dataInicio) && !String.isBlank(dataFim)) {
            whereComCamposDeFiltro += ' AND (DAY_ONLY(Check_in__c) >= '+dataInicio+' AND DAY_ONLY(Check_in__c) <= '+dataFim+' )';
        }
        
        return whereComCamposDeFiltro += ' AND '+this.validacaoParaTerHotel+this.ordenacaoELimitacaoDeQuantidade;
    }

    private List<String> obterCamposParaQuery() {
        String [] campos = new List<String>();
        campos.add('Numero_da_reserva__c');
        campos.add('Status__c');
        campos.add('Hotel__c ');
        campos.add('Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c');
        campos.add('Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c');
        campos.add('Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Cidade_Omnibees__c');
        campos.add('Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Estado_Omnibees__c');
        campos.add('Check_in__c');
        campos.add('Check_out__c');

        return campos;
    }
}