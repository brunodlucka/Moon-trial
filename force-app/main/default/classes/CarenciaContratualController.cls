global class CarenciaContratualController {
    @InvocableMethod
    public static List<CarenciaFlow> iniciar(List<String> contratoPaiIds){
        CarenciaFlow flow = new CarenciaFlow();
        List<CarenciaFlow> lista = new List<CarenciaFlow>();
        try {
            CarenciaContratualUseCase.Resultado resultado = new CarenciaContratualUseCase().verificarCumprimentoDaCarencia(contratoPaiIds[0]);
            flow.converterDo(resultado);
            lista.add(flow);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return lista;
    }

    global class CarenciaFlow {
        @InvocableVariable (label = 'Cumpriu Carência' required = true)
        global boolean cumpriuCarencia;

        public void converterDo(CarenciaContratualUseCase.Resultado resultado) {
            this.cumpriuCarencia = resultado.cumpriuCarencia;
        }
    }
}