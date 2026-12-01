#Include "TOTVS.CH"
#Include "RESTFUL.CH"

WSRESTFUL ZMARCAS DESCRIPTION "API de marcas de produto"
    WSDATA codigo AS STRING OPTIONAL

    WSMETHOD GET DESCRIPTION "Consulta uma marca" WSSYNTAX "/ZMARCAS?codigo={codigo}"
    WSMETHOD POST DESCRIPTION "Incluir uma marca" WSSYNTAX "/ZMARCAS"
END WSRESTFUL

WSMETHOD GET WSRECEIVE codigo WSSERVICE ZMARCAS
    Local oResp := JsonObject():New()
    Local cCod := IIf(Self:codigo == Nil, "", Self:codigo)

    Self:SetContentType("application/json")

    DbSelectArea("ZZ1")
    ZZ1 -> (DbSetOrder(1))

    If Empty(cCod) .Or. !ZZ1 -> (DbSeek(xFilial("ZZ1") + PadR(cCod, TamSX3("ZZ1_CODIGO")[1])))
        SetRestFault(404, "Marca não encontrada!")
        Return .F.
    EndIf

    oResp["codigo"] := AllTrim(ZZ1 -> ZZ1_CODIGO)
    oResp["descricao"] := AllTrim(ZZ1 -> ZZ1_DESC)
    oResp["ativo"] := ZZ1 -> ZZ1_ATIVO =="1"

    Self:SetResponse(oResp:ToJson())

Return .T.

WSMETHOD POST WSSERVICE ZMARCAS

    Local oBody := JsonObject():New()
    Local cErro := oBody:FromJson(Self:GetContent())
    Local cCod := ""

    Self:SetContentType("application/json")

    If cErro != Nil .Or. Empty(oBody["codigo"]) .Or. Empty(oBody["descricao"])
        SetRestFault(400, "Informe codigo e descricao")
        Return .F.
    EndIf

    cCod := PadR(oBody["codigo"], TamSX3("ZZ1_CODIGO")[1])

    DbSelectArea("ZZ1")
    ZZ1 -> (DbSetOrder(1))

    If ZZ1 -> (DbSeek(xFilial("ZZ1") + cCod))
        SetRestFault(400, "Marca ja cadastrada!")
        Return .F.
    EndIf

    RecLock("ZZ1", .T.)
        ZZ1 -> ZZ1_FILIAL := xFilial("ZZ1")
        ZZ1 -> ZZ1_CODIGO := cCod
        ZZ1 -> ZZ1_DESC := Upper(oBody["descricao"])
        ZZ1 -> ZZ1_ATIVO := "1"
        ZZ1 -> ZZ1_DTCAD := Date()
    ZZ1 -> (MsUnlock())

    Set:SetResponse('{"mensagem":"Marca incluida"}')
Return .T.
