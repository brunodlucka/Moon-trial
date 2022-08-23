public class ConsultaSerasaUseCase {
    private static final string REGULAR = 'Regular';
    private static final string PENDENTE_DE_REGULARIZACAO = 'Pendente de regularização';
    private static final string NULO = 'Nula';
    private static final string SUSPENSA = 'Suspensa';
    private static final string CANCELADA = 'Cancelada';
    private static final string NADA_CONSTA_CPF = 'NADA CONSTA PARA O CPF CONSULTADO';
    private static final string TITULAR_FALECIDO = 'Titular Falecido';
    private static final string SEM_OCORRENCIAS = 'Sem Ocorrências';


    public OpportunityRepository oppRepo;
    public AccountRepository accRepo;
    public Log log;

    public ConsultaSerasaUseCase(){
        this.accRepo = new AccountRepository();
        this.oppRepo = new OpportunityRepository();
        this.log = new Log();
    }

    public DadosSerasaDTO consultar(String id) {
        Opportunity opp = this.oppRepo.obterPor(id);

        //fluxo de consulta na tela de conta
        if(opp == null) {
            Account acc = accRepo.obterPorId(id);
            if(acc != null) {
                string dadosSerasaJson = acc.Retorno_Serasa__c;
                if(!String.isBlank(dadosSerasaJson)) {
                    return (DadosSerasaDTO)JSON.deserialize(dadosSerasaJson, DadosSerasaDTO.class);
                }
            }
        }
        //fluxo de consulta na tela de conta

        ProtocoloB49C protocolo = new ProtocoloB49C();
        P002 p002 = new P002();
        ConsultaSerasaUtils retorno = new ConsultaSerasaUtils();
        protocolo.setNumDoc(opp.CPF__c);

        DadosSerasaDTO dadosSerasa = new DadosSerasaDTO();
        if(opp.StageName == OpportunityPickListsValues.ANALISE_CREDITO && (opp.Data_do_Limite_de_Credito__c == null || opp.Data_do_Limite_de_Credito__c < Date.today())) {
            SerasaCallOut serasaCallOut =  new SerasaCallOut(log);
            String resposta = serasaCallOut.consultar(protocolo.toString()+p002.toString());
            
            RetornoSerasa retornoSerasa = retorno.preencheRetornoSerasa(resposta);
            dadosSerasa.cpf = opp.CPF__c;
            dadosSerasa.converter(retornoSerasa);

            Account conta = [SELECT Id, Retorno_Serasa__c FROM Account WHERE Id =: opp.AccountId];
            conta.Retorno_Serasa__c = JSON.serialize(dadosSerasa);
            update conta;

            this.log.salvar();
        }else {
            Account conta = [SELECT Id, Retorno_Serasa__c FROM Account WHERE Numero_do_Documento_1__c =: opp.CPF__c];
            if(!String.isBlank(conta.Retorno_Serasa__c))
                dadosSerasa = (DadosSerasaDTO)JSON.deserialize(conta.Retorno_Serasa__c, DadosSerasaDTO.class) ;
        }

        return dadosSerasa;
    }


    public class DadosSerasaDTO {
        @AuraEnabled public String cpf {get;set;}
        @AuraEnabled public String nome {get;set;}
        @AuraEnabled public String subTipo {get;set;}
        @AuraEnabled public String dataNasc {get;set;}
        @AuraEnabled public String dataNascForm {get;set;}
        @AuraEnabled public String nomeMae {get;set;}
        @AuraEnabled public String dataSit {get;set;}
        @AuraEnabled public String dataSitForm {get;set;}
        @AuraEnabled public String statusDoc {get;set;}
        @AuraEnabled public String scoreSerasa {get;set;}
        @AuraEnabled public String porcentagem {get;set;}
        @AuraEnabled public String pefinQuant {get;set;}
        @AuraEnabled public String pefinFinal {get;set;}
        @AuraEnabled public String pefinValor {get;set;}
        @AuraEnabled public String pefinInicial {get;set;}
        @AuraEnabled public String pefinOrigem {get;set;}
        @AuraEnabled public String pefinPeriodo {get;set;}
        @AuraEnabled public String refinQuant {get;set;}
        @AuraEnabled public String refinFinal {get;set;}
        @AuraEnabled public String refinValor {get;set;}
        @AuraEnabled public String refinInicial {get;set;}
        @AuraEnabled public String refinPeriodo {get;set;}
        @AuraEnabled public String refinOrigem {get;set;}
        @AuraEnabled public String chequeSFundoQuant {get;set;} 
        @AuraEnabled public String chequeSFundoPreco {get;set;} 
        @AuraEnabled public String chequeSFundoFinal {get;set;} 
        @AuraEnabled public String chequeSFundoInicial {get;set;} 
        @AuraEnabled public String chequeSFundoOrigem {get;set;}
        @AuraEnabled public String chequePeriodo {get;set;} 
        @AuraEnabled public String protestoQuant {get;set;}
        @AuraEnabled public String protestoFinal {get;set;}
        @AuraEnabled public String protestoValor {get;set;}
        @AuraEnabled public String protestoInicial {get;set;}
        @AuraEnabled public String protestoPeriodo {get;set;}
        @AuraEnabled public String protestoOrigem {get;set;}
        @AuraEnabled public String acaoJudidialQuant {get;set;}
        @AuraEnabled public String acaoJudidialFinal {get;set;}
        @AuraEnabled public String acaoJudidialValor {get;set;}
        @AuraEnabled public String acaoJudidialInicial {get;set;}
        @AuraEnabled public String acaoJudidialPeriodo {get;set;}
        @AuraEnabled public String acaoJudidialOrigem {get;set;}
        @AuraEnabled public String falenciaQuant {get;set;}
        @AuraEnabled public String falenciaFinal {get;set;}
        @AuraEnabled public String falenciaInicial {get;set;}
        @AuraEnabled public String falenciaPeriodo {get;set;}
        @AuraEnabled public String falenciaValor {get;set;}
        @AuraEnabled public String falenciaOrigem {get;set;}
        @AuraEnabled public List<ConsultaSpcDTO> consultasSPC {get;set;}
        @AuraEnabled public String dataSaida {get;set;}
        @AuraEnabled public Boolean erro {get;set;}
        @AuraEnabled public String erroMsg {get;set;}

        public DadosSerasaDTO (){
            this.consultasSPC = new List<ConsultaSpcDTO>();
        }

        public DadosSerasaDTO setErro(String msg) {
            erro = true;
            erroMsg = msg;
            return this;
        }

        public void converter(RetornoSerasa rs) {
            converterDadosPessoais(rs);
            converterHistoricoDeConsultas(rs);
            converterPefin(rs);
            converterRefin(rs);
            converterChequeSemFundo(rs);
            converterProtesto(rs);
            converterAcaoJudicial(rs);
           
            scoreSerasa = rs.i420?.reg00?.pontuacao?.valor.replaceFirst('^0+','');
            porcentagem = rs.i420?.reg00?.percentual?.valor;

            falenciaQuant = rs.notaNeg?.reg07?.qtdeTotal?.valor.replaceFirst('^0+','');
            if(falenciaQuant == null){
                falenciaQuant = SEM_OCORRENCIAS;
            }
            falenciaFinal = rs.notaNeg?.reg07?.dataFinal?.valor;
            falenciaInicial = rs.notaNeg?.reg07?.dataInical?.valor;
            if(falenciaFinal != null && falenciaInicial !=null){
                Integer yearFalencia = Integer.valueOf(falenciaInicial.substring(0, 4));
                Integer monthFalencia = Integer.valueOf(falenciaInicial.substring(4, 6));
                Integer dayFalencia = Integer.valueOf(falenciaInicial.substring(6, 8));
                Date dFalencia = Date.newInstance(yearFalencia, monthFalencia, dayFalencia);
                String dataIniFalencia = dFalencia.format();
                Integer yearFalenciaFin = Integer.valueOf(falenciaFinal.substring(0, 4));
                Integer monthFalenciaFin = Integer.valueOf(falenciaFinal.substring(4, 6));
                Integer dayFalenciaFin = Integer.valueOf(falenciaFinal.substring(6, 8));
                Date dFalenciaFin = Date.newInstance(yearFalenciaFin, monthFalenciaFin, dayFalenciaFin);
                String dataFinFalenciaForm = dFalenciaFin.format();
                falenciaPeriodo = dataIniFalencia + ' a ' + dataFinFalenciaForm;
            }
            falenciaValor = rs?.notaNeg?.reg07?.preco?.valor;
            if(falenciaValor != null){
                String cents = falenciaValor.substring(13,15);
                falenciaValor = falenciaValor.substring(0, 13);
                falenciaValor = falenciaValor.replaceFirst('^0+','');
                falenciaValor = 'R$ '+ falenciaValor + ',' + cents;
            }
            falenciaOrigem = rs.notaNeg?.reg07?.origem?.valor;          
         }
        
        private void converterDadosPessoais(RetornoSerasa rs) {
            nome = rs.i100?.i10000?.nome?.valor;
            subTipo = rs.i100?.i10099?.subTipo?.valor;
            if(subtipo == '99'){
                nome = NADA_CONSTA_CPF;
            }
            dataNasc = rs.i100?.i10000?.dataConfirm?.valor;

            if(dataNasc != null) {
            	Integer year = Integer.valueOf(dataNasc.substring(4, 8));
            	Integer month = Integer.valueOf(dataNasc.substring(2, 4));
            	Integer day = Integer.valueOf(dataNasc.substring(0, 2));
            	Date dn = Date.newInstance(year, month, day);
            	dataNascForm = dn.format();    
            }

            nomeMae = rs.i100?.i10100?.nomeMae?.valor;
            statusDoc = rs.i100?.i10000?.codSitCad?.valor;
            if( statusDoc == '2' ){
                statusDoc = REGULAR;
            }
            if(statusDoc == '3'){
                statusDoc = PENDENTE_DE_REGULARIZACAO;
            }
            if(statusDoc == '4'){
                statusDoc = NULO;
            }
            if( statusDoc == '6'){
                statusDoc = SUSPENSA;
            }
            if(statusDoc == '7'){
                statusDoc = TITULAR_FALECIDO;
            }
            if(statusDoc == '9'){
                statusDoc = CANCELADA;
            }
            dataSit =rs.i100?.i10000?.dataSit?.valor;
            if(dataSit != null){
                Integer yearSit = Integer.valueOf(dataSit.substring(4, 8));
                Integer monthSit = Integer.valueOf(dataSit.substring(2, 4));
                Integer daySit = Integer.valueOf(dataSit.substring(0, 2));
                Date ds = Date.newInstance(yearSit, monthSit, daySit);
                dataSitForm = ds.format();
            }
        }
        
        private void converterPefin(RetornoSerasa rs){
            pefinQuant = rs.notaNeg?.reg03?.qtdeTotal?.valor.replaceFirst('^0+','');
            if(pefinQuant == null){
                pefinQuant = SEM_OCORRENCIAS;
            }
            pefinInicial = rs.notaNeg?.reg03?.dataInicial?.valor;
            pefinValor = rs.notaNeg?.reg03?.preco?.valor;
            if(pefinValor != null){
                String cents = pefinValor.substring(13,15);
                pefinValor = pefinValor.substring(0, 13);
                pefinValor = pefinValor.replaceFirst('^0+','');
                pefinValor = 'R$ '+ pefinValor + ',' + cents;
            }
            pefinFinal = rs.notaNeg?.reg03?.dataFinal?.valor;
            if(pefinFinal != null && pefinInicial != null){
                Integer yearPefin = Integer.valueOf(pefinInicial.substring(0, 4));
                Integer monthPefin = Integer.valueOf(pefinInicial.substring(4, 6));
                Integer dayPefin = Integer.valueOf(pefinInicial.substring(6, 8));
                Date dPefin = Date.newInstance(yearPefin, monthPefin, dayPefin);
                String dataIniPefinForm = dPefin.format();
                Integer yearPefinFinal = Integer.valueOf(pefinFinal.substring(0, 4));
                Integer monthPefinFinal = Integer.valueOf(pefinFinal.substring(4, 6));
                Integer dayPefinFinal = Integer.valueOf(pefinFinal.substring(6, 8));
                Date dPefinFinal = Date.newInstance(yearPefinFinal, monthPefinFinal, dayPefinFinal);
                String dataFinPefinForm = dPefinFinal.format();
                pefinPeriodo = dataIniPefinForm + ' a ' + dataFinPefinForm;
            }
            pefinOrigem = rs.notaNeg?.reg03?.origem?.valor;
        }
        
        private void converterRefin(RetornoSerasa rs){
            refinQuant = rs.notaNeg?.reg04?.qtdeTotal?.valor.replaceFirst('^0+','');
            if(refinQuant == null){
                refinQuant = SEM_OCORRENCIAS;
            }
            refinInicial = rs.notaNeg?.reg04?.dataInical?.valor;
            refinValor = rs.notaNeg?.reg04?.preco?.valor;
            if(refinValor != null){
                String cents = refinValor.substring(13,15);
                refinValor = refinValor.substring(0, 13);
                refinValor = refinValor.replaceFirst('^0+','');
                refinValor = 'R$ '+ refinValor + ',' + cents;
            }
            refinFinal = rs.notaNeg?.reg04?.dataFinal?.valor;
            if(refinFinal != null && refinInicial != null){
                Integer yearRefin = Integer.valueOf(refinInicial.substring(0, 4));
                Integer monthRefin = Integer.valueOf(refinInicial.substring(4, 6));
                Integer dayRefin = Integer.valueOf(refinInicial.substring(6, 8));
                Date dRefin = Date.newInstance(yearRefin, monthRefin, dayRefin);
                String dataIniRefinForm = dRefin.format();
                Integer yearRefinFinal = Integer.valueOf(refinFinal.substring(0, 4));
                Integer monthRefinFinal = Integer.valueOf(refinFinal.substring(4, 6));
                Integer dayRefinFinal = Integer.valueOf(refinFinal.substring(6, 8));
                Date dRefinFinal = Date.newInstance(yearRefinFinal, monthRefinFinal, dayRefinFinal);
                String dataFinRefinForm = dRefinFinal.format();
                refinPeriodo = dataIniRefinForm + ' a ' + dataFinRefinForm;
            }
            refinOrigem = rs.notaNeg?.reg04?.origem?.valor;
        }
        
        private void converterChequeSemFundo(RetornoSerasa rs){
            chequeSFundoQuant = rs.notaNeg?.reg05?.qtdCheque?.valor.replaceFirst('^0+','');
            if(chequeSFundoQuant == null){
                chequeSFundoQuant = SEM_OCORRENCIAS;
            }
            chequeSFundoFinal = rs.notaNeg?.reg08?.dataFinal?.valor;
            chequeSFundoInicial = rs.notaNeg?.reg08?.dataInical?.valor;
            if(chequeSFundoFinal != null && chequeSFundoInicial !=null){
                Integer yearChequeFin = Integer.valueOf(chequeSFundoFinal.substring(0, 4));
                Integer monthChequeFin = Integer.valueOf(chequeSFundoFinal.substring(4, 6));
                Integer dayChequeFin = Integer.valueOf(chequeSFundoFinal.substring(6, 8));
                Date dChequeFin = Date.newInstance(yearChequeFin, monthChequeFin, dayChequeFin);
                String dataFinChequeForm = dChequeFin.format();
                Integer yearCheque = Integer.valueOf(chequeSFundoInicial.substring(0, 4));
                Integer monthCheque = Integer.valueOf(chequeSFundoInicial.substring(4, 6));
                Integer dayCheque = Integer.valueOf(chequeSFundoInicial.substring(6, 8));
                Date dCheque = Date.newInstance(yearCheque, monthCheque, dayCheque);
                String dataIniChequeForm = dCheque.format();
                chequePeriodo = dataIniChequeForm + ' a ' + dataFinChequeForm;
            }
            chequeSFundoPreco = rs.notaNeg?.reg08?.preco?.valor;
            if(chequeSFundoPreco != null){
                String cents = chequeSFundoPreco.substring(13,15);
                chequeSFundoPreco = chequeSFundoPreco.substring(0, 13);
                chequeSFundoPreco = chequeSFundoPreco.replaceFirst('^0+','');
                chequeSFundoPreco = 'R$ '+ chequeSFundoPreco + ',' + cents;
            }
            chequeSFundoOrigem = rs.notaNeg?.reg08?.origem?.valor;
        }
        
        private void converterProtesto(RetornoSerasa rs){
            protestoQuant = rs.notaNeg?.reg00?.qtdeTotal?.valor.replaceFirst('^0+','');
            if(protestoQuant == null){
                protestoQuant = SEM_OCORRENCIAS;
            }
            protestoValor = rs.notaNeg?.reg00?.valor?.valor;
            if(protestoValor != null){
                String cents = protestoValor.substring(13,15);
                protestoValor = protestoValor.substring(0, 13);
                protestoValor = protestoValor.replaceFirst('^0+','');
                protestoValor = 'R$ '+ protestoValor + ',' + cents;
            }
            protestoFinal = rs.notaNeg?.reg00?.dataFinal?.valor;
            protestoInicial = rs.notaNeg?.reg00?.dataInical?.valor;
            if(protestoFinal != null && protestoInicial !=null){
                Integer yearProtesto = Integer.valueOf(protestoInicial.substring(0, 4));
                Integer monthProtesto = Integer.valueOf(protestoInicial.substring(4, 6));
                Integer dayProtesto = Integer.valueOf(protestoInicial.substring(6, 8));
                Date dProtesto = Date.newInstance(yearProtesto, monthProtesto, dayProtesto);
                String dataIniProtestoForm = dProtesto.format();
                Integer yearProtestoFin = Integer.valueOf(protestoFinal.substring(0, 4));
                Integer monthProtestoFin = Integer.valueOf(protestoFinal.substring(4, 6));
                Integer dayProtestoFin = Integer.valueOf(protestoFinal.substring(6, 8));
                Date dProtestoFin = Date.newInstance(yearProtestoFin, monthProtestoFin, dayProtestoFin);
                String dataFinProtestoForm = dProtestoFin.format();
                protestoPeriodo = dataIniProtestoForm + ' a ' + dataFinProtestoForm;
            }
            protestoOrigem = rs.notaNeg?.reg00?.origem?.valor;
        }
        
        private void converterAcaoJudicial(RetornoSerasa rs){
            acaoJudidialQuant = rs.notaNeg?.reg01?.qtdeTotal?.valor.replaceFirst('^0+','');
            if(acaoJudidialQuant == null){
                acaoJudidialQuant = SEM_OCORRENCIAS;
            }
            acaoJudidialInicial = rs.notaNeg?.reg01?.dataInical?.valor;
            acaoJudidialValor = rs.notaNeg?.reg01?.preco?.valor;
            if(acaoJudidialValor != null){
                String cents = acaoJudidialValor.substring(13,15);
                acaoJudidialValor = acaoJudidialValor.substring(0, 13);
                acaoJudidialValor = acaoJudidialValor.replaceFirst('^0+','');
                acaoJudidialValor = 'R$ '+ acaoJudidialValor + ',' + cents;
            }
            acaoJudidialFinal = rs.notaNeg?.reg01?.dataFinal?.valor;
            if(acaoJudidialFinal != null && acaoJudidialInicial !=null){
                Integer yearAJ = Integer.valueOf(acaoJudidialInicial.substring(0, 4));
                Integer monthAJ = Integer.valueOf(acaoJudidialInicial.substring(4, 6));
                Integer dayAJ = Integer.valueOf(acaoJudidialInicial.substring(6, 8));
                Date dAcaoJudicial = Date.newInstance(yearAJ, monthAJ, dayAJ);
                String dataIniAJ = dAcaoJudicial.format();
                Integer yearAJFin = Integer.valueOf(acaoJudidialFinal.substring(0, 4));
                Integer monthAJFin = Integer.valueOf(acaoJudidialFinal.substring(4, 6));
                Integer dayAJFin = Integer.valueOf(acaoJudidialFinal.substring(6, 8));
                Date dAcaoJudicialFin = Date.newInstance(yearAJFin, monthAJFin, dayAJFin);
                String dataFinAJForm = dAcaoJudicialFin.format();
                acaoJudidialPeriodo = dataIniAJ + ' a ' + dataFinAJForm;
            }
            acaoJudidialOrigem = rs.notaNeg?.reg01?.origem?.valor;
        }
        
        private void converterHistoricoDeConsultas(RetornoSerasa rs) {            
            for(I31002 i31002 : rs.i310?.reg01){
                ConsultaSpcDTO consulta = new ConsultaSpcDTO();
                consulta.dataCons = i31002?.dataCons?.valor;
                if(consulta.dataCons != null){
                    Integer yearDataCons = Integer.valueOf(consulta.dataCons.substring(0, 4));
                    Integer monthDataCons = Integer.valueOf(consulta.dataCons.substring(4, 6));
                    Integer dayDataCons = Integer.valueOf(consulta.dataCons.substring(6, 8));
                    Date dCons = Date.newInstance(yearDataCons, monthDataCons, dayDataCons);
                    consulta.dataCons = dCons.format();
                }
                consulta.nomeConsulta = i31002?.nomeDaEmpresa?.valor;
                consultasSPC.add(consulta);
            }
        }
    }

    public class ConsultaSpcDTO {
        @AuraEnabled public String dataCons {get;set;}
        @AuraEnabled public String nomeConsulta {get;set;}
    }
}