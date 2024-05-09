/**
 * @Author: Paulo Santana
 * @Descrição: Classe auxiliar para posicionar data. 
 * Isso para que na hora do teste regras negociais não falhem quando a regra exige uma data específica
 * @Data: 09/05/2024
 */

 public virtual class CustomDate {
    
    private static Date current = null;
    private static CustomDate currentCustomDate;

    public static CustomDate getCurrent() {

        if(currentCustomDate == null) {
            currentCustomDate = new CustomDate();
        }
        return currentCustomDate;

    }

    public static Date today() {

    if(current == null)
        {
            return Date.today();
        }
    return current;

    }

    protected void setCurrent(Date newDate) {
        CustomDate.current = newDate;
    }

}