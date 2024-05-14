// AtualizarPeriodoVindi - Configuração para path de períodos onde se pode 
// ConsultarPeridosVindi - Configuração para path de perídos onde se pode consultar períodos

public class PeriodoVindiCallout extends BaseCallOut {
   
    Log log;
   
    public PeriodoVindiCallout() {
        this.log = new Log();
    }
    
    public List<Period> ListarPeriodosPeloIdAssinatura(String idAssinatura) {
        
        Map<String, String> mapParams = new Map<String, String> {
            'query' => 'subscription_id=' + idAssinatura,
            'sort_by' => 'cycle',
            'sort_order' => 'desc'
        };
        
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultarPeridosVindi')
        .setParams(mapParams)
        .send();
        
        if(erroServico())
        throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        
        VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);
        
        return periodResponse?.periods;
    }
    
    public Period atualizarPeriodo(Double periodId, UpdatePeriodCommand updateCommand) {
        
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('AtualizarPeriodoVindi')
        .setBody(JSON.serialize(updateCommand, true))
        .mergeEndpointField('{id}', String.valueOf(periodId))
        .send();
        
        if(erroServico())
        throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);

        return periodResponse?.period;
    }

    public class VindiPeriodResponse {

        public Period period { get; set;}
        public List<Period> periods { get; set;}
        public List<Error> errors { get; set; }
        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class Period {
        public Double id { get; set; }
        public Integer cycle { get; set; }
        public Date billing_at { get; set; }
        public Date start_at { get; set; }
        public Date end_at { get; set; }

        public UpdatePeriodCommand CreateUpdateCommand() {

            return new UpdatePeriodCommand((Date)billing_at, (Date)end_at);
            
        }

        public Boolean isCurrent() {

            Date currentToday = CustomDate.today();


            return currentToday >= start_at && currentToday <= end_at;
        }
    }

    public class UpdatePeriodCommand {
        public string billing_at {get; private set;} 
        public string end_at {get; private set;} 

        public UpdatePeriodCommand(Date billing_at, Date end_at) {
            this.billing_at = CSUtils.formatDateTimeUTC(billing_at);
            this.end_at = CSUtils.formatDateTimeUTC(end_at);
        }

        public UpdatePeriodCommand changeBillingAt(Date billing_at) {
            this.billing_at = CSUtils.formatDateTimeUTC(billing_at);

            return this;
        }

        public UpdatePeriodCommand changeEndAt(Date end_at) {
            this.end_at = CSUtils.formatDateTimeUTC(end_at);
            return this;
        }
    }

}