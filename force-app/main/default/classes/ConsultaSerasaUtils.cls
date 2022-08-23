public class ConsultaSerasaUtils {

    public static I100 populaRegistroI100(String retornoSerasa){

        Integer indexReg = 0;
        I100 i100 = new I100();
        if(retornoSerasa.contains('I10000')){
            indexReg = retornoSerasa.indexOf('I10000');
            I10000 i10000 = new I10000();
            i10000.populaI10000(retornoSerasa.substring(indexReg, indexReg + I10000.TAMANHO));
            i100.i10000 = i10000;
            indexReg = 0;
        }

        if(retornoSerasa.contains('I10099')){
            indexReg = retornoSerasa.indexOf('I10099');
            I10099 i10099 = new I10099();
            i10099.populaI10099(retornoSerasa.substring(indexReg, indexReg + I10099.TAMANHO));
            i100.i10099 = i10099;
            indexReg = 0;
        }

        if(retornoSerasa.contains('I10100')){
            indexReg = retornoSerasa.indexOf('I10100');
            I10100 i10100 = new I10100();
            i10100.populaI10100(retornoSerasa.substring(indexReg, indexReg + I10100.TAMANHO));
            i100.i10100 = i10100;
        }

        return i100;
    }

    public static I310 populaRegistroI310(String retornoSerasa){
        Integer indexReg = 0;
        I310 i310 = new I310();

        if(retornoSerasa.contains('I31002')){
            do{
                indexReg = retornoSerasa.indexOf('I31002', indexReg);
                I31002 i31002 = new I31002();
                i31002.populaI31002(retornoSerasa.substring(indexReg, indexReg + I31002.TAMANHO));
                i310.reg01.add(i31002);
                indexReg += 5;
            } while(retornoSerasa.substring(indexReg).contains('I31002'));
            indexReg = 0;
        }

        return i310;
    }

    public static I420 populaRegistroI420(String retornoSerasa){

        I420 i420 = new I420();

        if(retornoSerasa.contains('I42000')){
            I42000 i42000 = new I42000();
            i42000.populaI42000(retornoSerasa.substring(retornoSerasa.indexOf('I42000'), retornoSerasa.indexOf('I42000') + I42000.TAMANHO));
            i420.reg00 = i42000;
        }

        return i420;
    }


    public static AnotacoesNegativas popolaNotasNegativas(String retornoSerasa){
        Integer indexReg = 0;
        AnotacoesNegativas notaNeg = new AnotacoesNegativas();
        if(retornoSerasa.contains('I11000')){
            indexReg = retornoSerasa.indexOf('I11000', indexReg);
            I11000 i11000 = new I11000();
            i11000.populaI11000(retornoSerasa.substring(indexReg, indexReg + I11000.TAMANHO));
            notaNeg.reg00 = i11000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I12000')){
            indexReg = retornoSerasa.indexOf('I12000', indexReg);
            I12000 i12000 = new I12000();
            i12000.populaI12000(retornoSerasa.substring(indexReg, indexReg + I12000.TAMANHO));
            notaNeg.reg01 = i12000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I22000')){
            indexReg = retornoSerasa.indexOf('I22000', indexReg);
            I22000 i22000 = new I22000();
            i22000.populaI22000(retornoSerasa.substring(indexReg, indexReg + I22000.TAMANHO));
            notaNeg.reg03 = i22000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I14000')){
            indexReg = retornoSerasa.indexOf('I14000', indexReg);
            I14000 i14000 = new I14000();
            i14000.populaI14000(retornoSerasa.substring(indexReg, indexReg + I14000.TAMANHO));
            notaNeg.reg04 = i14000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I15000')){
            indexReg = retornoSerasa.indexOf('I15000', indexReg);
            I15000 i15000 = new I15000();
            i15000.populaI15000(retornoSerasa.substring(indexReg, indexReg + I15000.TAMANHO));
            notaNeg.reg07 = i15000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I16000')){
            indexReg = retornoSerasa.indexOf('I16000', indexReg);
            I16000 i16000 = new I16000();
            i16000.populaI16000(retornoSerasa.substring(indexReg, indexReg + I16000.TAMANHO));
            notaNeg.reg08 = i16000;
            indexReg = 0;
        }
        if(retornoSerasa.contains('I17001')){
            indexReg = retornoSerasa.indexOf('I17001', indexReg);
            I17001 i17001 = new I17001();
            i17001.populaI17001(retornoSerasa.substring(indexReg, indexReg + I17001.TAMANHO));
            notaNeg.reg05 = i17001;
            indexReg = 0;
        }
        
        return notaNeg;
    }

    public static T999 populaRegistroT999(String retornoSerasa){

        if(retornoSerasa.contains('T999')){
            T999 t999 = new T999();
            t999.populaT999(retornoSerasa.substring(retornoSerasa.indexOf('T999'), retornoSerasa.indexOf('T999') + T999.TAMANHO));
            return t999;
        }
        return null;
    }

    public RetornoSerasa preencheRetornoSerasa(String retornoSerasa) {
        RetornoSerasa dadosPopulados = new RetornoSerasa();
        dadosPopulados.i100 = populaRegistroI100(retornoSerasa);
        dadosPopulados.i310 = populaRegistroI310(retornoSerasa);
        dadosPopulados.i420 = populaRegistroI420(retornoSerasa);
        dadosPopulados.t999 = populaRegistroT999(retornoSerasa);
        dadosPopulados.notaNeg = popolaNotasNegativas(retornoSerasa);

        if (dadosPopulados.t999 == null){
            return null;
        }

        return dadosPopulados;
    }

}