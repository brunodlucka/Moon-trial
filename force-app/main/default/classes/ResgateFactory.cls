/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Resgate
 * @Data: 10/05/2022
 */

public class ResgateFactory {
    public Resgate__c criarResgate(Carta_de_Credito__c cartaCredito) {
        Resgate__c resgate = new Resgate__c();
        resgate.Conta__c =(String)cartaCredito.Conta__c;
        resgate.Caso__c =(String)cartaCredito.Caso__c;
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        resgate.recordTypeId = ResgateTipoDeRegistro.DESCONTO_MENSALIDADE;

        return resgate;
    }

    public Resgate__c criarResgate(CriarResgateInput entrada) {
        Resgate__c resgate = new Resgate__c();

        resgate.Caso__c = entrada.obterIdDoCaso();
        resgate.Conta__c = entrada.obterIdDaConta();
        resgate.Assinatura__c = entrada.obterIdDaAssinatura();
        resgate.Numero_da_reserva__c = entrada.obterNumeroDaReserva();
        resgate.Status__c = entrada.obterStatus();
        resgate.RecordTypeId = entrada.obterIdDoTipoDeRegistro();
		resgate.Id_Omnibees__c = entrada.obterUniqueID();
        resgate.Data_Cancelamento_Gratis__c = entrada.obterDataCancelamentoGratis();
        resgate.Check_in__c = entrada.obterDataDeCheckIn();
        resgate.Check_out__c = entrada.obterDataDeCheckOut();
        resgate.Administracao_Hotelaria__c = entrada.obterIdDaAdministracaoHotelaria();
        resgate.Pontuacao_da_reserva__c = entrada.obterPontuacaoDaReserva();
        resgate.Valor__c = entrada.obterValor();
        resgate.Valor_da_reserva__c = entrada.obterValorDaReserva();
		resgate.Quantidade_de_ciclos_descontados__c = entrada.obterQuantidadeCiclosDescontados();
        return resgate;
    }

    public List<Item_de_resgate__c> criarItemDeResgate(List<CriarItemDeResgateInput> entrada) 
    {
        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/   

        List<Item_de_resgate__c> lstItemDeResgate = new List<Item_de_resgate__c>();
        for(CriarItemDeResgateInput itemInput: entrada)
        {
            Item_de_resgate__c itemDeResgate = new Item_de_resgate__c();
            itemDeResgate.Resgate__c = itemInput.obterIdDoResgate();
            itemDeResgate.Item__c = itemInput.obterItem();
            itemDeResgate.RoomId__c = itemInput.obterRoomId();
            itemDeResgate.RecordTypeId = itemInput.obterIdDoTipoDeRegistro();
            itemDeResgate.Nome_do_quarto__c = itemInput.obterNomeDoQuarto();
            itemDeResgate.Descricao_do_quarto__c = itemInput.obterDescricaoDoQuarto();
            itemDeResgate.Politica_de_cancelamento__c = itemInput.obterPoliticaDeCancelamento();
            itemDeResgate.Regime_de_alimentacao__c = itemInput.obterRegimeDeAlimentacao();
            itemDeResgate.Extras_incluidos__c = itemInput.obterExtrasIncluidos();
            itemDeResgate.IndexNumber__c = itemInput.obterIndexNumber();
            itemDeResgate.Valor__c = itemInput.obterValorConvertido();

            lstItemDeResgate.add(itemDeResgate);
        }

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/

        return lstItemDeResgate;
    }

    public class CriarResgateInput 
    {
        private Id idDoTipoDeRegistro;
        private Id idDoCaso;
        private Id idDaConta;
        private Id idDaAssinatura;
        private String numeroDaReserva;
        private String status;
        private String uniqueID;
        private Date dataCancelamentoGratis;
        private Datetime dataDeCheckIn;
        private Datetime dataDeCheckOut;
        private Id idDaAdministracaoHotelaria;
        private Decimal pontuacaoDaReserva;
        private Decimal valor;
        private Decimal valorDaReserva;
        private Integer codigoHotel;
		private Integer quantidadeCiclosDescontados;
        
        public void definirUniqueID (String uniqueID) {
            this.uniqueID = uniqueID;
        }

        public void definirCodigoHotel (Integer codigoHotel) {
            this.codigoHotel = codigoHotel;
        }
        
        public void definirQuantidadeCiclosDescontados (Integer quantidadeCiclosDescontados) {
           this.quantidadeCiclosDescontados = quantidadeCiclosDescontados;
        }

        private Integer obterCodigoHotel() {
            return this.codigoHotel;
        }

        private String obterUniqueID() {
            return this.uniqueID;
        }
        
        public void definirTipoDeRegistroComoResgate() {
            this.idDoTipoDeRegistro = ResgateTipoDeRegistro.RESERVA;
        }
        
        public void definirTipoDeRegistro(Id tipoRegistro) {
            this.idDoTipoDeRegistro = tipoRegistro;
        }

        public void definirIdDoCaso(Id idDoCaso) {
            this.idDoCaso = idDoCaso;
        }
        
        public void definirIdDaAssinatura(Id idDaAssinatura) {
            this.idDaAssinatura = idDaAssinatura;
        }

        public void definirIdDaConta(id idDaConta) {
            this.idDaConta = idDaConta;
        }

        public void definirStatusComoConfirmado() {
            this.status = ResgatePickListsValues.CONFIRMADO;
        }
        
         public void definirStatus(String status) {
            this.status = status;
        }

        public void definirNumeroDaReserva(String numeroDaReserva) {
            this.numeroDaReserva = numeroDaReserva;
        }
        
        public Integer obterQuantidadeCiclosDescontados () {
           return this.quantidadeCiclosDescontados;
        }

        private Id obterIdDoCaso() {
            return idDoCaso;
        }

        private Id obterIdDaConta() {
            return idDaConta;
        }

        private Id obterIdDoTipoDeRegistro() {
            return idDoTipoDeRegistro;
        }
        
         private Id obterIdDaAssinatura() {
            return idDaAssinatura;
        }

        private String obterNumeroDaReserva() {
            return numeroDaReserva;
        }

        private String obterStatus() {
            return status;
        }

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/         

        public void definirDataCancelamentoGratis(Date dataCancelamentoGratis) {
            this.dataCancelamentoGratis = dataCancelamentoGratis;
        }

        public void definirDataDeCheckIn(Date dataDeCheckIn, String horarioDeCheckIn) {
            this.dataDeCheckIn = convertDatetime(dataDeCheckIn, horarioDeCheckIn);
        }

        public void definirDataDeCheckOut(Date dataDeCheckOut, String horarioDeCheckOut){
            this.dataDeCheckOut = convertDatetime(dataDeCheckOut, horarioDeCheckOut);
        }

        public void definirIdDaAdministracaoHotelaria(Id idDaAdministracaoHotelaria) {
            this.idDaAdministracaoHotelaria = idDaAdministracaoHotelaria;
        }             
        
        public void definirPontuacaoDaReserva(Integer pontuacaoDaReserva) {
            this.pontuacaoDaReserva = pontuacaoDaReserva;
        }

        public void definirValor(Decimal valor) {
            this.valor = valor;
        }

        public void definirValorDaReserva(Decimal valorDaReserva) {
            this.valorDaReserva = valorDaReserva;
        }        
        
        private Date obterDataCancelamentoGratis() {
            return dataCancelamentoGratis;
        }

        private Datetime obterDataDeCheckIn() {
            return dataDeCheckIn;
        }

        private Datetime obterDataDeCheckOut() {
            return dataDeCheckOut;
        }

        private Id obterIdDaAdministracaoHotelaria() {
            return idDaAdministracaoHotelaria;
        }

        private Decimal obterPontuacaoDaReserva() {
            return pontuacaoDaReserva;
        }        

        private Decimal obterValor() {
            return valor;
        }   

        private Decimal obterValorDaReserva() {
            return valorDaReserva;
        }           
        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/
        
    }

    public class CriarItemDeResgateInput 
    {
        private Id idDoTipoDeRegistro;
        private Id idDoResgate;
        private String item;

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        private String nomeDoQuarto;
        private String descricaoDoQuarto;
        private String politicaDeCancelamento;
        private String regimeDeAlimentacao;
        private String extrasIncluidos;
        private Integer quantidadeQuartos;
        private Integer roomId;
        private String indexNumber;
        private Decimal valorConvertido;
        
        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/        

        public void definirTipoDeRegistroComoHotelReservaClubeMontreal() {
            this.idDoTipoDeRegistro = ItemDeResgateTipoDeRegistro.HOTEL_RESERVA_CLUBE_MONTREAL;
        }

        public void definirIdDoResgate(Id idDoResgate) {
            this.idDoResgate = idDoResgate;
        }

        public void definirItemComoHospedagem() {
            this.item = ItemDeResgatePickListsValues.ITEM_HOSPEDAGEM;
        } 

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        public void definirNomeDoQuarto(String nomeDoQuarto) {
            this.nomeDoQuarto = nomeDoQuarto;
        }

        public void definirDescricaoDoQuarto(String descricaoDoQuarto) {
            this.descricaoDoQuarto = descricaoDoQuarto;
        }

        public void definirPoliticaDeCancelamento(String politicaDeCancelamento) {
            this.politicaDeCancelamento = politicaDeCancelamento;
        }
        
        public void definirRegimeDeAlimentacao(String regimeDeAlimentacao) {
            this.regimeDeAlimentacao = regimeDeAlimentacao;
        }

        public void definirExtrasIncluidos(String extrasIncluidos) {
            if (String.isNotEmpty(extrasIncluidos)) {
                String titulo = Label.txtExtrasIncluidosNaTarifaOmnibees + ' ';
                this.extrasIncluidos = extrasIncluidos.replace(titulo, '');
            }
        }
        
        public void definirQuantidadeQuartos(Integer quantidadeQuartos) {
            this.quantidadeQuartos = quantidadeQuartos;
        }
        
        public void definirRoomId(Integer roomId) {
            this.roomId = roomId;
        }

        public void definirIndexNumber(String indexNumber) {
            this.indexNumber = indexNumber;
        }

        public void definirValorConvertido(Decimal valorConvertido) {
            this.valorConvertido = valorConvertido;
        }

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/   


        private Id obterIdDoResgate() {
            return idDoResgate;
        }
        
        public Integer obterQuantidadeQuartos(){
            return quantidadeQuartos;
        }
        
        public Integer obterRoomId(){
            return roomId;
        }

        private Id obterIdDoTipoDeRegistro() {
            return idDoTipoDeRegistro;
        }

        private String obterItem() {
            return item;
        }

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        private String obterNomeDoQuarto() {
            return nomeDoQuarto;
        }

        private String obterDescricaoDoQuarto() {
            return descricaoDoQuarto;
        }

        private String obterPoliticaDeCancelamento() {
            return politicaDeCancelamento;
        }
        
        private String obterRegimeDeAlimentacao() {
            return regimeDeAlimentacao;
        }    

        private String obterExtrasIncluidos() {
            return extrasIncluidos;
        }

        private String obterIndexNumber() {
            return indexNumber;
        }

        private Decimal obterValorConvertido() {
            return valorConvertido;
        }

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/           
    }


    /**
     * @Author: Daniel Fehnle
     * @Descrição: Método útil com propósito de converter para data/hora com hora a ser especificada
     * @Data: 18/08/2022
     *
     * @Author: Gabriel Oliveira 
     * @Alteração: Ajuste para preencher corretamente horários de meio dia e meia noite.
     * @Data: 06/02/2023
     */
    public static Datetime convertDatetime(Date dtInput, String strTime) {
        List<String> splitTime = strTime.split(' ');
        List<String> splitTime2 = splitTime[0].split(':');
        String abreviacao = splitTime[1];

        String horaSemMinutos = splitTime2[0];
        Integer intHoraSemMinutos = Integer.valueOf(horaSemMinutos);
        String minutos = splitTime2[1];

        Integer horaFormatada = obterHoraFormatada(intHoraSemMinutos, abreviacao);

        Time timeChange = Time.newInstance(horaFormatada, Integer.valueOf(minutos), 0, 0);
        system.debug('timeChange==> ' + timeChange);

        Datetime dtToReturn = Datetime.newInstance(dtInput, timeChange);
        system.debug('dtToReturn==> ' + dtToReturn);

        return dtToReturn;
    }

    private static Integer obterHoraFormatada(Integer intHoraSemMinutos, String abreviacao) {
        Integer horaFormatada = 0;

        if(estaAntesDoMeioDia(abreviacao)) {
            if(intHoraSemMinutos == 12) {
                return horaFormatada;
            }
            return intHoraSemMinutos;
        }

        if(intHoraSemMinutos == 12) {
            return intHoraSemMinutos;
        }
        horaFormatada = intHoraSemMinutos + 12;
        return horaFormatada;
    }

    private static Boolean estaAntesDoMeioDia(String abreviacao) {
        return abreviacao.indexOf('AM') != -1;
    }

}