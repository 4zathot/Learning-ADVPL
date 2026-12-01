#Include "TOTVS.CH"

User Function ZCEP(cCep)

    Local oRest := Nil
    Local oJson := JsonObject():New()
    Local aHeader := {"Accept: application/json"}
    Local cErro := "" 

    Default cCep:="01001000"

    oRest := FWRest():New("https://viacep.com.br")
    oRest:SetPath("/ws/" + cCep + "/json/")

    If oRest:Get(aHeader)
        cErro := oJson:FromJson(oRest:GetResult())

        If cErro == Nil
            MsgInfo(oJson["logradouro"] + " - " + oJson["localidade"] + "/" + oJson["uf"], "Endereço")
        Else
            MsgStop("Resposta Invalida: " + cErro)
        EndIf
    Else
        MsgStop("Falha na chamada: " + oRest:GetLastError())
    EndIf
Return Nil
