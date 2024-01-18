public with sharing class StringUtils {

    public static String removerCaracterEspecial(String palavra){

        try {
            if(palavra != null){
            
                Map<String, String> parametroReplaceMap = new Map<String, String>{
                    'A' => '[ÁÀÂÃ]',
                    'E' => '[ÉÈÊ]',
                    'I' => '[ÍÌÎ]',
                    'O' => '[ÓÒÔÕ]',
                    'U' => '[ÚÙ]',
                    'C' => '[Ç]',
                    ''  => '[^a-zA-Z\\s]'
                };
                
                Set<String> letraSemAcentoSet = parametroReplaceMap.keySet();
                
                for (String letraSemAcento : letraSemAcentoSet){
                    
                    String parametroReplace = parametroReplaceMap.get(letraSemAcento);
                    
                    palavra = palavra.replaceAll(parametroReplace, letraSemAcento);
                }
            }
        } catch (Exception excecao) {
            Log log = new Log();
            log.excecao(excecao);
        }
        
        return palavra;
    }
}