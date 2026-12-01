#Include "TOTVS.CH"

User Function ZJOB001()
    Local lAbriu := .F.
    Local nAtivas := 0

    If Select("SX2") == 0
        ConOut("[ZJOB001] Inicio: " + Time())

        DbSelectArea("ZZ1")
        ZZ1 -> (DbSetOrder(1))
        ZZ1 -> (DbSeek(xFilial("ZZ1")))

        While !ZZ1 -> (EoF()) .And. ZZ1 -> ZZ1_FILIAL == xFilial("ZZ1")
            nAtivas += IIf(ZZ1 -> ZZ1_ATIVO == "1", 1, 0)
            ZZ1 -> (DbSkip())
        EndDo

        ConOut("[ZJOB001] Marcas ativas: " + cValToChar(nAtivas))
        ConOut("[ZJOB001] Fim: " + Time())

        UnlockByName("ZJOB001", .T., .T.)
    Else
        ConOut("[ZJOB001] Ja existe uma execucao em andamento.")
    EndIf

    If lAbriu
        RpcClearEnv()
    EndIf
Return Nil

Static Function SchedDef()
Return {"P", "PARAMDEF", "", {}, "Contagem de marcas ativas"}
