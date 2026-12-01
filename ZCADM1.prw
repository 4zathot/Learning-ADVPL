#Include "TOTVS.CH"
#Include "FWMVCDEF.CH"

#Include "TOTVS.CH"
#Include "FWMVCDEF.CH"

User Function ZCADM1()
    Private oMainWnd := Nil

    RpcSetEnv("99", "01", "admin ", "Deadpool0!", "CFG", "ZCADM1", {})

    DEFINE WINDOW oMainWnd FROM 0,0 TO 0,0 TITLE "Teste MVC"
    ACTIVATE WINDOW oMainWnd MAXIMIZED ON INIT (ZCADM1Brw(), oMainWnd:End())

Return Nil

Static Function ZCADM1Brw()
    Local oBrowse := FWMBrowse():New()

    oBrowse:SetAlias("ZZ1")
    oBrowse:SetDescription("Cadastro de Marcas")
    oBrowse:Activate()

Return Nil

Static Function MenuDef()
Return FWMVCMenu("ZCADM1")

Static Function ModelDef()
    Local oStruZZ1 := FWFormStruct(1, "ZZ1")
    Local oModel   := MPFormModel():New("ZCADM1M", /*bPre*/, {|oMdl| ValidaOk(oMdl)})

    oModel:AddFields("ZZ1MASTER", /*cOwner*/, oStruZZ1)
    oModel:SetPrimaryKey({"ZZ1_FILIAL", "ZZ1_CODIGO"})
    oModel:SetDescription("Cadastro de Marcas")
    oModel:GetModel("ZZ1MASTER"):SetDescription("Dados da Marca")

Return oModel

Static Function ViewDef()
    Local oModel   := FWLoadModel("ZCADM1")
    Local oStruZZ1 := FWFormStruct(2, "ZZ1")
    Local oView    := FWFormView():New()

    oView:SetModel(oModel)
    oView:AddField("VIEW_ZZ1", oStruZZ1, "ZZ1MASTER")
    oView:CreateHorizontalBox("TELA", 100)
    oView:SetOwnerView("VIEW_ZZ1", "TELA")

Return oView

Static Function ValidaOk(oModel)
    Local lRet  := .T.
    Local nOper := oModel:GetOperation()
    Local cDesc := AllTrim(oModel:GetValue("ZZ1MASTER", "ZZ1_DESC"))
    Local cCodigo := PadR(oModel:GetValue("ZZ1MASTER", "ZZ1_CODIGO"), TamSX3("ZZ1_CODIGO")[1])
    Local aArea  := GetArea()

    If (nOper == MODEL_OPERATION_INSERT .Or. nOper == MODEL_OPERATION_UPDATE) .And. Len(cDesc) < 3
        Help(, , "ZCADM1", , "A descrição deve ter pelo menos 3 caracteres.", 1, 0)
        lRet := .F.
    EndIf

    If lRet .And. nOper == MODEL_OPERATION_INSERT
        DbSelectArea("ZZ1")
        ZZ1->(DbSetOrder(1))   // índice 1: ZZ1_FILIAL + ZZ1_CODIGO

        If ZZ1->(DbSeek(xFilial("ZZ1") + cCodigo))
            Help(, , "ZCADM1", , "Já existe uma marca com o código " + AllTrim(cCodigo) + ".", 1, 0)
            lRet := .F.
        EndIf
    EndIf

    RestArea(aArea)
    
Return lRet
