public with sharing class StringUtils {

    public static String removerCaracterEspecial(String palavra){

        try {
            if(palavra != null){
            
                Map<String, String> parametroReplaceMap = new Map<String, String>{
                    'A' => '[ÁÀÂÃ]',
                    'a' => '[áàâã]',
                    'E' => '[ÉÈÊ]',
                    'e' => '[éèê]',
                    'I' => '[ÍÌÎ]',
                    'i' => '[íìî]',
                    'O' => '[ÓÒÔÕ]',
                    'o' => '[óòôõ]',
                    'U' => '[ÚÙ]',
                    'u' => '[úù]',
                    'C' => '[Ç]',
                    'c' => '[ç]',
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