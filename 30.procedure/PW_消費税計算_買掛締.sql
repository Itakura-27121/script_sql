if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_Á”ïÅŒvZ_”ƒŠ|’÷]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_Á”ïÅŒvZ_”ƒŠ|’÷]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PW_Á”ïÅŒvZ_”ƒŠ|’÷
     @varCreateDateTime    nvarchar(26)
    ,@varAspitId           nvarchar(60)
    ,@bitSeikyuRenkeiFlag  bit = 0
AS
BEGIN
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [PW_Á”ïÅŒvZ_”ƒŠ|’÷]
 *  ‹@”\ŠT—v    : “`•[’PˆÊ‚ÌÁ”ïÅŒvZ‚ğÀ{i“`•[ƒf[ƒ^‚Ìì¬j
 *  ˆø”        : @varCreateDateTime   : ì¬“ú
 *              : @varAspitID          : AspitID
 *              : @bitSeikyuRenkeiFlag : ¿‹˜AŒgƒtƒ‰ƒOiƒIƒvƒVƒ‡ƒ“j
 *  –ß‚è’l      : ³íI—¹F0  ƒfƒbƒhƒƒbƒNF2003  ƒ^ƒCƒ€ƒAƒEƒgF2002  ‚»‚Ì‘¼ˆÙíI—¹F2001
 *  ”õl        : –‘O‚ÉˆÈ‰ºƒe[ƒuƒ‹‚ÉŒvZ‘ÎÛƒf[ƒ^‚Ì“o˜^‚ğ‚µ‚Ä‚¨‚­–
 *              :   EW_Á”ïÅŒvZ_”ƒŠ|’÷
 *  XV—š—ğ    : Rev 19.05.21 No.18_015 ŒyŒ¸Å—¦‘Î‰(s-57) V‹Kì¬ by ”’…
 *              : Rev 19.11.12 help-4845 M_Šé‹Æd“üæ.Á”ïÅ‹æ•ª‚ªŠOÅˆÈŠO‚Ìê‡‚Ì“®ìC³ by —é–Ø
 *              : Rev.22.9.25  No.81 ¿‹ƒVƒXƒeƒ€ŠJ”­x‰‡is-1115j by —é–Ø
 *              : Rev.22.11.07 help-8606 ”ƒŠ|’÷‚ªƒGƒ‰[‚Æ‚È‚è‚Å‚«‚È‚¢ by —é–Ø
 *              : Rev.23.9.8   help-10020 ¿‹ƒVƒXƒeƒ€˜AŒg‚Ì’²®“`•[Äì¬‚ª³‚µ‚­s‚í‚ê‚È‚¢ by —é–Ø
 *              : Rev.23.12.12 V2A9-861 ƒg[ƒz[—l”ƒŠ|ƒVƒXƒeƒ€i2ŸƒtƒF[ƒYjis-1263j by —é–Ø
 *              : Rev 24.6.6   V2A9-869 ¿‹‘ƒVƒXƒeƒ€‚ÌFC‘Î‰is-1268j by ì‘º
 *              : Rev.24.6.12  V2A9-1000 ’²®“`•[‚É‚¨‚¯‚é‰È–Úcd•”–åcdw’è‚ÌŒ by —é–Ø—²m
 *              : Rev.25.2.25  V2A9-1010 d“üæ‰c‹ÆŠ–ˆ‚ÌÁ”ïÅŒvZ‘Î‰is-1303j by R‰º
 *              : Rev.25.3.7   V2A9-1126 ¿‹‘ƒVƒXƒeƒ€‚ÌFC‘Î‰(‰c‹ÆŠo—Íƒpƒ^[ƒ“’Ç‰Á)is-1376j by R‰º
 ************************************************************************/
    DECLARE @strSQL                     NVARCHAR(MAX)  -- SQL•¶
    DECLARE @strParam                   NVARCHAR(MAX)  -- ƒpƒ‰ƒ[ƒ^
    DECLARE @errorCode                  INT            -- ƒGƒ‰[ƒR[ƒh

    DECLARE @vcrReducedTaxStartDate     varchar(10)    -- ŒyŒ¸Å—¦ŠJn“ú
    DECLARE @vcrNewTaxStartDate         varchar(10)    -- VÁ”ïÅŠJn“ú
    DECLARE @monOldTaxRate              money          -- ‹ŒÁ”ïÅ—¦
    DECLARE @monNewTaxRate              money          -- VÁ”ïÅ—¦
    DECLARE @monOldReducedTaxRate       money          -- ‹ŒŒyŒ¸Å—¦
    DECLARE @monNewReducedTaxRate       money          -- VŒyŒ¸Å—¦

    DECLARE @numKigyoCode               numeric(8,0)   -- Šé‹ÆCD
    DECLARE @numShiiresakiCode          numeric(8,0)   -- d“üæCD
    DECLARE @numOutTaxCalculationKubun  numeric(1,0)   -- OUT_Á”ïÅŒvZ•û–@‹æ•ª
    DECLARE @numInAdjustmentDenpyoBumon  numeric(4,0)   -- IN_MŠé‹Æd“üæ_’²®“`•[o—Í•”–å
    DECLARE @numInAdjustmentDenpyoKamoku numeric(4,0)   -- IN_MŠé‹Æd“üæ_’²®“`•[o—Í‰È–Ú
    DECLARE @numInTaxCalculationKubun   numeric(1,0)   -- IN_MŠé‹Æd“üæ_Á”ïÅŒvZ‹æ•ªi0:Šé‹Æ¿‹’PˆÊ 1:“`•[’PˆÊ 2:“X•Ü¿‹’PˆÊ 3:•”–å¿‹’PˆÊ 4:‰c‹ÆŠ¿‹’PˆÊ 5:FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ 6:‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ 9:’ ‡d“üæ¿‹’PˆÊj
                                                       --   ¦5A6‚ÍM_Šé‹Æd“üæ‚É‚Í‘¶İ‚µ‚È‚¢‚ªA¿‹ƒVƒXƒeƒ€˜AŒg—p‚É€”õ
                                                       --   ¦9‚ÍM_Šé‹Æd“üæ‚É‚Í‘¶İ‚µ‚È‚¢‚ªATOHOƒzƒXƒg˜AŒg—p‚É€”õ
    DECLARE @numTaxRoundMethodKbn       numeric(1,0)   -- IN_MŠé‹Æd“üæ_Á”ïÅ’[”ˆ—‹æ•ª
    DECLARE @numTaxRoundKeta            numeric(1,0)   -- IN_MŠé‹Æd“üæ_Á”ïÅ’[”Œ…”
    DECLARE @numSumRoundMethodKbn       numeric(1,0)   -- IN_MŠé‹Æd“üæ_‡Œv’[”ˆ—‹æ•ª
    DECLARE @numSumRoundKeta            numeric(1,0)   -- IN_MŠé‹Æd“üæ_‡Œv’[”Œ…”
    DECLARE @varNewMethodStartDate      varchar(10)    -- Á”ïÅŒvZ•û–@Ø‘Ö“úiIN_MŠé‹Æd“üæ_Á”ïÅŒvZ•û–@Ø‘ÖŒ“xAIN_MŠé‹Æd“üæ_’÷“új
    DECLARE @numTaxKubun                numeric(1,0)   -- IN_MŠé‹Æd“üæ_Á”ïÅ‹æ•ª
    DECLARE @varGetsudoStartDay         varchar(10)    -- TMP_”ƒŠ|’÷Œ“xŠJn“ú
    DECLARE @varGetsudoEndDay           varchar(10)    -- TMP_”ƒŠ|’÷Œ“xI—¹“ú


    DECLARE @intDataCount               int            -- ƒf[ƒ^”


    /*--------------------------------------------------------------------------------
     * CTRL01@ƒVƒXƒeƒ€İ’è’l‚ğæ“¾i‹¤’Ê‰Šúˆ—j
     *--------------------------------------------------------------------------------*/
    BEGIN  --M_ºİÄÛ°Ù‚æ‚èŒyŒ¸Å—¦ŠJn“úAVÁ”ïÅŠJn“úA‹ŒÁ”ïÅ—¦AVÁ”ïÅ—¦A‹ŒŒyŒ¸Å—¦AVŒyŒ¸Å—¦‚ğæ“¾‚·‚é

        SET @strSQL = ''
        SET @strSQL = @strSQL + 'SELECT @reducedTaxStartDate = [ŒyŒ¸Å—¦ŠJn“ú] '
        SET @strSQL = @strSQL + '     , @newTaxStartDate     = [VÁ”ïÅŠJn“ú] '
        SET @strSQL = @strSQL + '     , @oldTaxRate          = [‹ŒÁ”ïÅ—¦] '
        SET @strSQL = @strSQL + '     , @newTaxRate          = [VÁ”ïÅ—¦] '
        SET @strSQL = @strSQL + '     , @oldReducedTaxRate   = [‹ŒŒyŒ¸Å—¦] '
        SET @strSQL = @strSQL + '     , @newReducedTaxRate   = [VŒyŒ¸Å—¦] '
        SET @strSQL = @strSQL + '  FROM [M_ºİÄÛ°Ù] WITH (NOLOCK)'
        SET @strSQL = @strSQL + ' WHERE [ID] = 1 '
        --SQLÀs
        SET @strParam = ''
        SET @strParam = @strParam + '  @reducedTaxStartDate varchar(10) OUTPUT'
        SET @strParam = @strParam + ', @newTaxStartDate     varchar(10) OUTPUT'
        SET @strParam = @strParam + ', @oldTaxRate          money OUTPUT'
        SET @strParam = @strParam + ', @newTaxRate          money OUTPUT'
        SET @strParam = @strParam + ', @oldReducedTaxRate   money OUTPUT'
        SET @strParam = @strParam + ', @newReducedTaxRate   money OUTPUT'
        EXECUTE sp_executesql @strSQL ,@strParam
        , @reducedTaxStartDate = @vcrReducedTaxStartDate OUTPUT
        , @newTaxStartDate     = @vcrNewTaxStartDate OUTPUT
        , @oldTaxRate          = @monOldTaxRate OUTPUT
        , @newTaxRate          = @monNewTaxRate OUTPUT
        , @oldReducedTaxRate   = @monOldReducedTaxRate OUTPUT
        , @newReducedTaxRate   = @monNewReducedTaxRate OUTPUT
        SET @errorCode = @@error
        IF @errorCode <> 0 GOTO Error_Back

    END


    /*--------------------------------------------------------------------------------
     * CTRL02@ƒf[ƒ^“o˜^æ‚Æ‚È‚éƒ[ƒNƒe[ƒuƒ‹‚Ì–‘Oíœ
     *--------------------------------------------------------------------------------*/
    BEGIN

        SET @strSQL = ''
        SET @strSQL = @strSQL + 'DELETE '
        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] '
        SET @strSQL = @strSQL + ' WHERE [ì¬“ú] = @createDateTime  '
        SET @strSQL = @strSQL + '   AND [AspitID] = @aspitID '
        --SQLÀs
        SET @strParam = ''
        SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
        SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
        EXECUTE sp_executesql @strSQL, @strParam
        , @createDateTime = @varCreateDateTime
        , @aspitID        = @varAspitId
        SET @errorCode = @@error
        IF @errorCode <> 0 GOTO Error_Back


        SET @strSQL = ''
        SET @strSQL = @strSQL + 'DELETE '
        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] '
        SET @strSQL = @strSQL + ' WHERE [ì¬“ú] = @createDateTime  '
        SET @strSQL = @strSQL + '   AND [AspitID] = @aspitID '
        --SQLÀs
        SET @strParam = ''
        SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
        SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
        EXECUTE sp_executesql @strSQL, @strParam
        , @createDateTime = @varCreateDateTime
        , @aspitID        = @varAspitId
        SET @errorCode = @@error
        IF @errorCode <> 0 GOTO Error_Back


        SET @strSQL = ''
        SET @strSQL = @strSQL + 'DELETE '
        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF] '
        SET @strSQL = @strSQL + ' WHERE [ì¬“ú] = @createDateTime  '
        SET @strSQL = @strSQL + '   AND [AspitID] = @aspitID '
        --SQLÀs
        SET @strParam = ''
        SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
        SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
        EXECUTE sp_executesql @strSQL, @strParam
        , @createDateTime = @varCreateDateTime
        , @aspitID        = @varAspitId
        SET @errorCode = @@error
        IF @errorCode <> 0 GOTO Error_Back

    END


    /*--------------------------------------------------------------------------------
     * CTRL03@ŒvZ‚É—˜—p‚·‚é€–Ú‚ÌXV
     *--------------------------------------------------------------------------------*/
    BEGIN

        SET @strSQL = ''
        SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷] ' 
        SET @strSQL = @strSQL + '   SET [TMP_”ƒŠ|’÷Œ“xŠJn“ú] = LEFT(dbo.fn_GetGetsudoHanni2(IN_”ƒŠ|’÷Œ“x, IN_MŠé‹Æd“üæ_’÷“ú, 1),10) '
        SET @strSQL = @strSQL + '     , [TMP_”ƒŠ|’÷Œ“xI—¹“ú] = RIGHT(dbo.fn_GetGetsudoHanni2(IN_”ƒŠ|’÷Œ“x, IN_MŠé‹Æd“üæ_’÷“ú, 1),10) '
        SET @strSQL = @strSQL + '     , [OUT_Á”ïÅŒvZ•û–@‹æ•ª]   =  '
        SET @strSQL = @strSQL + '          CASE WHEN [IN_”ƒŠ|’÷Œ“x] < LEFT(@reducedTaxStartDate, 7) THEN 1  '
        SET @strSQL = @strSQL + '               WHEN [IN_”ƒŠ|’÷Œ“x] < [IN_MŠé‹Æd“üæ_Á”ïÅŒvZ•û–@Ø‘ÖŒ“x] THEN 2  '
        SET @strSQL = @strSQL + '               WHEN [IN_MŠé‹Æd“üæ_Á”ïÅŒvZ•û–@‹æ•ª] = 2 THEN 4  '
        SET @strSQL = @strSQL + '               ELSE 3 '
        SET @strSQL = @strSQL + '          END '
        SET @strSQL = @strSQL + ' WHERE [ì¬“ú] = @createDateTime '
        SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitID '
        --SQLÀs
        SET @strParam = ''
        SET @strParam = @strParam + '  @reducedTaxStartDate nvarchar(10)'
        SET @strParam = @strParam + ', @createDateTime      nvarchar(26)'
        SET @strParam = @strParam + ', @aspitID             nvarchar(60)'
        EXECUTE sp_executesql @strSQL, @strParam
        , @reducedTaxStartDate = @vcrReducedTaxStartDate
        , @createDateTime      = @varCreateDateTime
        , @aspitID             = @varAspitId
        SET @errorCode = @@error
        IF @errorCode <> 0 GOTO Error_Back

    END


    /*--------------------------------------------------------------------------------
     * Šé‹Æd“üæƒŠƒXƒg‚ğæ“¾
     *--------------------------------------------------------------------------------*/
    BEGIN --W_Á”ïÅŒvZ_”ƒŠ|’÷‚©‚çŠé‹ÆCDAd“üæCD‚ğæ“¾‚·‚é
        DECLARE csrKigyoShiiresakiCode CURSOR LOCAL FOR 
        SELECT [IN_Šé‹ÆCD] 
             , [IN_d“üæCD] 
             , [OUT_Á”ïÅŒvZ•û–@‹æ•ª] 
             , ISNULL([IN_MŠé‹Æd“üæ_’²®“`•[o—Í•”–å], 0) AS IN_MŠé‹Æd“üæ_’²®“`•[o—Í•”–å
             , ISNULL([IN_MŠé‹Æd“üæ_’²®“`•[o—Í‰È–Ú], 0) AS IN_MŠé‹Æd“üæ_’²®“`•[o—Í‰È–Ú
             , [IN_MŠé‹Æd“üæ_Á”ïÅŒvZ‹æ•ª] 
             , [IN_MŠé‹Æd“üæ_Á”ïÅ’[”ˆ—‹æ•ª] 
             , [IN_MŠé‹Æd“üæ_Á”ïÅ’[”Œ…”]
             , [IN_MŠé‹Æd“üæ_‡Œv’[”ˆ—‹æ•ª] 
             , [IN_MŠé‹Æd“üæ_‡Œv’[”Œ…”]
             , LEFT(dbo.fn_GetGetsudoHanni2([IN_MŠé‹Æd“üæ_Á”ïÅŒvZ•û–@Ø‘ÖŒ“x], [IN_MŠé‹Æd“üæ_’÷“ú], 1), 10) AS Á”ïÅŒvZ•û–@Ø‘Ö“ú
             , [IN_MŠé‹Æd“üæ_Á”ïÅ‹æ•ª] 
             , [TMP_”ƒŠ|’÷Œ“xŠJn“ú] 
             , [TMP_”ƒŠ|’÷Œ“xI—¹“ú] 
          FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH(NOLOCK)
         WHERE [ì¬“ú] = @varCreateDateTime
           AND [AspitID] = @varAspitId

    END

    --ƒJ[ƒ\ƒ‹‚ÌƒI[ƒvƒ“ 
    OPEN csrKigyoShiiresakiCode

    --ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç‚İ 
    FETCH NEXT FROM csrKigyoShiiresakiCode 
          INTO @numKigyoCode,
               @numShiiresakiCode,
               @numOutTaxCalculationKubun,
               @numInAdjustmentDenpyoBumon,
               @numInAdjustmentDenpyoKamoku,
               @numInTaxCalculationKubun,
               @numTaxRoundMethodKbn,
               @numTaxRoundKeta,
               @numSumRoundMethodKbn,
               @numSumRoundKeta,
               @varNewMethodStartDate,
               @numTaxKubun,
               @varGetsudoStartDay,
               @varGetsudoEndDay

    --‘ÎÛƒf[ƒ^‚ª‚ ‚éê‡‚Ì‚İˆ— 
    IF @@FETCH_STATUS <> -1 
    BEGIN

        --æ“¾Œ”•ªŒJ‚è•Ô‚· 
        WHILE @@FETCH_STATUS <> -1  
        BEGIN

            /*--------------------------------------------------------------------------------
             * CTRL04@ŒvZƒ[ƒNƒf[ƒ^‚ğ“o˜^
             *--------------------------------------------------------------------------------*/

            /*--------------------------------------------------------------------------------
             * y‹ŒÅ—¦z‚Ìˆ—
             *--------------------------------------------------------------------------------*/
            BEGIN

                BEGIN --i‚PjŒ»sWŒvƒ[ƒN‚ğ“o˜^

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] ( '
                    SET @strSQL = @strSQL + '       [ì¬“ú] '
                    SET @strSQL = @strSQL + '     , [AspitID] '
                    SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                    SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                    SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                    SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                    SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                    SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    IF @numOutTaxCalculationKubun <> 1
                    BEGIN
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    END
                    SET @strSQL = @strSQL + '     ) '
                    SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•ÜCD] AS “X•ÜCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[•”–åCD] AS •”–åCD '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[d“üæ‰c‹ÆŠCD] AS d“üæ‰c‹ÆŠCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[’ ‡d“üæCD] AS ’ ‡d“üæCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[‹ŒÅ—¦ƒtƒ‰ƒO]'
                    SET @strSQL = @strSQL + '     , 8 AS Á”ïÅ—¦ '
                    SET @strSQL = @strSQL + '     , 8 AS Á”ïÅ—¦_ŒyŒ¸ '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    IF @numOutTaxCalculationKubun <> 1
                    BEGIN
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[“àÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[“àÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[HF.[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    END
                    SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK)'
                    SET @strSQL = @strSQL + ' INNER JOIN'
                    SET @strSQL = @strSQL + '       (SELECT [S_d“ü“`•[HF].[Šé‹ÆCD] '

                    --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                    SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                 --Šé‹Æ¿‹’PˆÊ
                                                 WHEN 0 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --“X•Ü¿‹’PˆÊ
                                                 WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD], 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --‰c‹ÆŠ¿‹’PˆÊ
                                                 WHEN 4 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 5 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                 --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 6 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                 --’ ‡d“üæ¿‹’PˆÊ
                                                 WHEN 9 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) AS [’ ‡d“üæCD], 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                 ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD], 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                             END 

                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD] '
                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]             ) AS “X•Ü“`•[‡Œv‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]         ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]       ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]                 ) AS “`•[‡Œv‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]             ) AS “`•[ŠOÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END *        [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]           ) AS “`•[ŠOÅÁ”ïÅ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]  , 0)) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz], 0)) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz], 0)) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz]      , 0)) AS “`•[“àÅ‘ÎÛ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz]    , 0)) AS “`•[“àÅÁ”ïÅ‹àŠz '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * IsNull([S_d“ü“`•[»ÌŞHF].[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]    , 0)) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                    SET @strSQL = @strSQL + '        FROM [S_d“ü“`•[HF] WITH (NOLOCK)'
                    IF @numInTaxCalculationKubun = 4
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 5
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 6
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 9
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [S_Ä°Î°”­’“`•[•t‰Áî•ñHF] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                    END
                    SET @strSQL = @strSQL + '        LEFT JOIN'
                    SET @strSQL = @strSQL + '             [S_d“ü“`•[»ÌŞHF] WITH (NOLOCK)'
                    SET @strSQL = @strSQL + '          ON [S_d“ü“`•[»ÌŞHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                    SET @strSQL = @strSQL + '         AND [S_d“ü“`•[»ÌŞHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                    SET @strSQL = @strSQL + '       WHERE [S_d“ü“`•[HF].[Šé‹ÆCD]   = @kigyoCode  '
                    SET @strSQL = @strSQL + '         AND [S_d“ü“`•[HF].[d“üæCD] = @shiiresakiCode  '
                    IF @bitSeikyuRenkeiFlag = 1
                        SET @strSQL = @strSQL + '         AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2  '
                    SET @strSQL = @strSQL + '         AND [S_d“ü“`•[HF].[x•¥‹æ•ª] = 0  '
                    SET @strSQL = @strSQL + '         AND [S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş] = 1  '
                    SET @strSQL = @strSQL + '         AND [S_d“ü“`•[HF].[¸Zd“ü“ú] BETWEEN @getsudoStartDay AND @getsudoEndDay  '
                    SET @strSQL = @strSQL + '       GROUP BY'
                    SET @strSQL = @strSQL + '             [S_d“ü“`•[HF].[Šé‹ÆCD]'

                    --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                    SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                 --Šé‹Æ¿‹’PˆÊ
                                                 WHEN 0 THEN ' '
                                                 --“X•Ü¿‹’PˆÊ
                                                 WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD] '
                                                 --‰c‹ÆŠ¿‹’PˆÊ
                                                 WHEN 4 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) '
                                                 --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 5 THEN ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                 --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 6 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) ' + 
												             ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                 --’ ‡d“üæ¿‹’PˆÊ
                                                 WHEN 9 THEN ', IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) '
                                                 --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                 ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD] '
                                             END 

                    SET @strSQL = @strSQL + '           , [S_d“ü“`•[HF].[d“üæCD]'
                    SET @strSQL = @strSQL + '           , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                    SET @strSQL = @strSQL + '       ) AS  d“ü“`•[HF'
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = d“ü“`•[HF.[Šé‹ÆCD]  '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = d“ü“`•[HF.[d“üæCD] '
                    SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @newTaxStartDate   varchar(10)'
                    SET @strParam = @strParam + ', @createDateTime    nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID           nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode         numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode    numeric(8)'
                    SET @strParam = @strParam + ', @getsudoStartDay   varchar(10)'
                    SET @strParam = @strParam + ', @getsudoEndDay     varchar(10)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @newTaxStartDate   = @vcrReducedTaxStartDate
                    , @createDateTime    = @varCreateDateTime
                    , @aspitID           = @varAspitId
                    , @kigyoCode         = @numKigyoCode
                    , @shiiresakiCode    = @numShiiresakiCode
                    , @getsudoStartDay   = @varGetsudoStartDay
                    , @getsudoEndDay     = @varGetsudoEndDay
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

                BEGIN --i‚QjÄŒvZƒ[ƒN‚ğ“o˜^iÁ”ïÅÄŒvZ‚ğ“¯‚És‚¤j

                    IF @numOutTaxCalculationKubun = 1
                    BEGIN --ŒyŒ¸Å—¦ŠJn‘O‚Ìê‡AÄŒvZƒ[ƒN“o˜^‚Æ“¯‚ÉÁ”ïÅŒvZ‚ğÀs

                        SET @strSQL = ''
                        SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] ( '
                        SET @strSQL = @strSQL + '       [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[‡Œv‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '     ) '
                        SET @strSQL = @strSQL + 'SELECT [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[‡Œv‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz], [TMP_Á”ïÅ—¦], 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]    , [TMP_Á”ïÅ—¦], 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                        SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                        SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                        SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                        SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 1'
                        --SQLÀs
                        SET @strParam = ''
                        SET @strParam = @strParam + '  @taxRoundKeta       numeric(1)'
                        SET @strParam = @strParam + ', @taxRoundMethodKbn  numeric(1)'
                        SET @strParam = @strParam + ', @newMethodStartDate varchar(10)'
                        SET @strParam = @strParam + ', @baseDate           varchar(10)'
                        SET @strParam = @strParam + ', @createDateTime     nvarchar(26)'
                        SET @strParam = @strParam + ', @aspitID            nvarchar(60)'
                        SET @strParam = @strParam + ', @kigyoCode          numeric(8)'
                        SET @strParam = @strParam + ', @shiiresakiCode     numeric(8)'
                        EXECUTE sp_executesql @strSQL, @strParam
                        , @taxRoundKeta       = @numTaxRoundKeta
                        , @taxRoundMethodKbn  = @numTaxRoundMethodKbn
                        , @newMethodStartDate = @varNewMethodStartDate
                        , @baseDate           = @varGetsudoEndDay
                        , @createDateTime     = @varCreateDateTime
                        , @aspitID            = @varAspitId
                        , @kigyoCode          = @numKigyoCode
                        , @shiiresakiCode     = @numShiiresakiCode
                        SET @errorCode = @@error
                        IF @errorCode <> 0 GOTO Error_Back

                    END
                    ELSE
                    BEGIN --ŒyŒ¸Å—¦ŠJnŒã‚Ìê‡A“`•[ÄWŒv‚Ìã‚ÅŒvZ‚ğÀs

                        BEGIN --‡@ÄŒvZƒ[ƒN‚Ì“o˜^

                            SET @strSQL = ''
                            SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ]'
                            SET @strSQL = @strSQL + '     ( [ì¬“ú] '
                            SET @strSQL = @strSQL + '     , [AspitID] '
                            SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                            SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                            SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                            SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                            SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                            SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                            SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                            SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                            SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                            SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                            SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                            SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ü‚½‚Í@3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 2 OR @numOutTaxCalculationKubun = 3
                            BEGIN
                                SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                                SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                            END
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ü‚½‚Í@4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 2 OR @numOutTaxCalculationKubun = 4
                            BEGIN
                                SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                                SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz] '
                            END
                            SET @strSQL = @strSQL + '     ) '
                            SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '
                            SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '
                            SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•ÜCD] AS “X•ÜCD '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[•”–åCD] AS •”–åCD '
                            SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[d“üæ‰c‹ÆŠCD] AS d“üæ‰c‹ÆŠCD '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[’ ‡d“üæCD] AS ’ ‡d“üæCD '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[FCµ°Å°Šé‹ÆCD] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[‹ŒÅ—¦ƒtƒ‰ƒO] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦_ŒyŒ¸] '    
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ü‚½‚Í@3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 2 OR @numOutTaxCalculationKubun = 3
                            BEGIN
                                SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                                SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz] '
                            END
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ü‚½‚Í@4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 2 OR @numOutTaxCalculationKubun = 4
                            BEGIN
                                SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                                SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz] '
                            END
                            SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + ' INNER JOIN'
                            SET @strSQL = @strSQL + '       (SELECT [S_d“ü“`•[HF].[Šé‹ÆCD] '

                            --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                            SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                         --Šé‹Æ¿‹’PˆÊ
                                                         WHEN 0 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                         --“X•Ü¿‹’PˆÊ
                                                         WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD], 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                         --‰c‹ÆŠ¿‹’PˆÊ
                                                         WHEN 4 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                         --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                         WHEN 5 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                         --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                         WHEN 6 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                         --’ ‡d“üæ¿‹’PˆÊ
                                                         WHEN 9 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) AS [’ ‡d“üæCD], 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                         --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                         ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD], 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     END 

                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD] '
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO] '
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                            SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2 THEN [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                            SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2 THEN [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 2
                            BEGIN
                                SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0 THEN [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz '
                                SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0 THEN [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[ŠOÅ‘ÎÛ‹àŠz '
                                SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1 THEN [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
                                SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1 THEN [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[“àÅ‘ÎÛ‹àŠz '
                            END
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 3
                            BEGIN
                                SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                                SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                                SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                                SET @strSQL = @strSQL + '              ELSE 0  '
                                SET @strSQL = @strSQL + '          END ) '
                                SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz'
                                SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                                SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                                SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                                SET @strSQL = @strSQL + '              ELSE 0  '
                                SET @strSQL = @strSQL + '          END ) '
                                SET @strSQL = @strSQL + '    ) AS “`•[ŠOÅ‘ÎÛ‹àŠz'
                            END
                            --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                            IF @numOutTaxCalculationKubun = 4  
                            BEGIN
                                SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                                SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                                SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                                SET @strSQL = @strSQL + '              ELSE 0  '
                                SET @strSQL = @strSQL + '          END ) '
                                SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz'
                                SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                                SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                                SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                                SET @strSQL = @strSQL + '              ELSE 0  '
                                SET @strSQL = @strSQL + '          END ) '
                                SET @strSQL = @strSQL + '    ) AS “`•[“àÅ‘ÎÛ‹àŠz'
                            END
                            SET @strSQL = @strSQL + '          FROM [S_d“ü“`•[HF] WITH (NOLOCK) '
                            IF @numInTaxCalculationKubun = 4
                            BEGIN
                                SET @strSQL = @strSQL + '        LEFT JOIN'
                                SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                                SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                                SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                                SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                            END
                            IF @numInTaxCalculationKubun = 5
                            BEGIN
                                SET @strSQL = @strSQL + '        LEFT JOIN'
                                SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                                SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                                SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                            END
                            IF @numInTaxCalculationKubun = 6
                            BEGIN
                                SET @strSQL = @strSQL + '        LEFT JOIN'
                                SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                                SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                                SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                                SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                                SET @strSQL = @strSQL + '        LEFT JOIN'
                                SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                                SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                                SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                            END
                            IF @numInTaxCalculationKubun = 9
                            BEGIN
                                SET @strSQL = @strSQL + '        LEFT JOIN'
                                SET @strSQL = @strSQL + '             [S_Ä°Î°”­’“`•[•t‰Áî•ñHF] WITH (NOLOCK)'
                                SET @strSQL = @strSQL + '          ON [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                                SET @strSQL = @strSQL + '         AND [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                            END
                            SET @strSQL = @strSQL + '          LEFT JOIN [S_d“ü“`•[»ÌŞHF] WITH (NOLOCK) '    
                            SET @strSQL = @strSQL + '            ON [S_d“ü“`•[»ÌŞHF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD] '  
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[»ÌŞHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '  
                            SET @strSQL = @strSQL + '          LEFT JOIN [S_d“ü“`•[MF] WITH (NOLOCK) '    
                            SET @strSQL = @strSQL + '            ON [S_d“ü“`•[MF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD] '  
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[MF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '  
                            SET @strSQL = @strSQL + '         WHERE [S_d“ü“`•[HF].[Šé‹ÆCD] = @kigyoCode  '
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[d“üæCD] = @shiiresakiCode  '
                            IF @bitSeikyuRenkeiFlag = 1
                                SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2  '
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[x•¥‹æ•ª] = 0  '
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş] = 1  '
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[¸Zd“ü“ú] BETWEEN @getsudoStartDay AND @getsudoEndDay  '
                            SET @strSQL = @strSQL + '         GROUP BY'
                            SET @strSQL = @strSQL + '               [S_d“ü“`•[HF].[Šé‹ÆCD]'

                            --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                            SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                         --Šé‹Æ¿‹’PˆÊ
                                                         WHEN 0 THEN ' '
                                                         --“X•Ü¿‹’PˆÊ
                                                         WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD] '
                                                         --‰c‹ÆŠ¿‹’PˆÊ
                                                         WHEN 4 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) '
                                                         --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                         WHEN 5 THEN ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                         --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                         WHEN 6 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) ' + 
														             ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                         --’ ‡d“üæ¿‹’PˆÊ
                                                         WHEN 9 THEN ', IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) '
                                                         --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                         ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD] '
                                                     END 

                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD]'
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                            SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                            SET @strSQL = @strSQL + '       ) AS  d“ü“`•[  '
                            SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = d“ü“`•[.[Šé‹ÆCD]  '
                            SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = d“ü“`•[.[d“üæCD] '
                            SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                            SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                            SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                            SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                            --SQLÀs
                            SET @strParam = ''
                            SET @strParam = @strParam + '  @newTaxStartDate   varchar(10)'
                            SET @strParam = @strParam + ', @oldTaxRate        money'
                            SET @strParam = @strParam + ', @newTaxRate        money'
                            SET @strParam = @strParam + ', @oldReducedTaxRate money'
                            SET @strParam = @strParam + ', @newReducedTaxRate money'
                            SET @strParam = @strParam + ', @createDateTime    nvarchar(26)'
                            SET @strParam = @strParam + ', @aspitID           nvarchar(60)'
                            SET @strParam = @strParam + ', @kigyoCode         numeric(8)'
                            SET @strParam = @strParam + ', @shiiresakiCode    numeric(8)'
                            SET @strParam = @strParam + ', @getsudoStartDay   varchar(10)'
                            SET @strParam = @strParam + ', @getsudoEndDay     varchar(10)'
                            SET @strParam = @strParam + ', @sumRoundKeta      numeric(1,0)'
                            SET @strParam = @strParam + ', @sumRoundMethodKbn numeric(1,0)'
                            EXECUTE sp_executesql @strSQL, @strParam
                            , @newTaxStartDate   = @vcrReducedTaxStartDate
                            , @oldTaxRate        = @monOldTaxRate
                            , @newTaxRate        = @monNewTaxRate
                            , @oldReducedTaxRate = @monOldReducedTaxRate
                            , @newReducedTaxRate = @monNewReducedTaxRate
                            , @createDateTime    = @varCreateDateTime
                            , @aspitID           = @varAspitId
                            , @kigyoCode         = @numKigyoCode
                            , @shiiresakiCode    = @numShiiresakiCode
                            , @getsudoStartDay   = @varGetsudoStartDay
                            , @getsudoEndDay     = @varGetsudoEndDay
                            , @sumRoundMethodKbn = @numSumRoundMethodKbn
                            , @sumRoundKeta      = @numSumRoundKeta
                            SET @errorCode = @@error
                            IF @errorCode <> 0 GOTO Error_Back

                        END

                        BEGIN --‡AÁ”ïÅ‚ÌÄŒvZ‚ğs‚¤

                            SET @strSQL = ''
                            SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] ' 
                            IF @numTaxKubun = 0
                            BEGIN --Á”ïÅ‹æ•ª‚ªŠOÅ‚Ìê‡AÁ”ïÅŒvZ‚ğÀ{
                                --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  2FƒCƒ“ƒ{ƒCƒX”ñ‘Î‰ŒvZ•û–@@‚Ìê‡
                                IF @numOutTaxCalculationKubun = 2
                                BEGIN
                                    SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz], 8, 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz], 8, 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]    , 8, 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[“àÅ‘ÎÛ‹àŠz]    , 8, 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                END
                                --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                                IF @numOutTaxCalculationKubun = 3
                                BEGIN
                                    SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz], 8, 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]    , 8, 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                END
                                --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                                IF @numOutTaxCalculationKubun = 4  
                                BEGIN
                                    SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz], 8, 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[“àÅ‘ÎÛ‹àŠz]    , 8, 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                                END
                            END
                            ELSE
                            BEGIN --Á”ïÅ‹æ•ª‚ª“àÅ‚Ü‚½‚Í”ñ‰ÛÅ‚Ìê‡AÁ”ïÅ‚Í"0"ŒÅ’èi“àÅ‚Ìê‡‚à"0"‚Æ‚·‚é‚Ì‚Í‹Œd—l‚ğˆø‚«Œp‚¬j
                                SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] = 0'
                                SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] = 0'
                                SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]     = 0'
                                SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz]     = 0'
                            END
                            SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                            SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                            SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                            SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                            SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 1'
                            --SQLÀs
                            SET @strParam = ''
                            SET @strParam = @strParam + '  @taxRoundKeta       numeric(1)'
                            SET @strParam = @strParam + ', @taxRoundMethodKbn  numeric(1)'
                            SET @strParam = @strParam + ', @newMethodStartDate varchar(10)'
                            SET @strParam = @strParam + ', @baseDate           varchar(10)'
                            SET @strParam = @strParam + ', @createDateTime     nvarchar(26)'
                            SET @strParam = @strParam + ', @aspitID            nvarchar(60)'
                            SET @strParam = @strParam + ', @kigyoCode          numeric(8)'
                            SET @strParam = @strParam + ', @shiiresakiCode     numeric(8)'
                            EXECUTE sp_executesql @strSQL, @strParam
                            , @taxRoundKeta       = @numTaxRoundKeta
                            , @taxRoundMethodKbn  = @numTaxRoundMethodKbn
                            , @newMethodStartDate = @varNewMethodStartDate
                            , @baseDate           = @varGetsudoEndDay
                            , @createDateTime     = @varCreateDateTime
                            , @aspitID            = @varAspitId
                            , @kigyoCode          = @numKigyoCode
                            , @shiiresakiCode     = @numShiiresakiCode
                            SET @errorCode = @@error
                            IF @errorCode <> 0 GOTO Error_Back

                        END

                        BEGIN --‡BÄŒvZƒ[ƒN“à‚ÌWŒvŒvZ

                            SET @strSQL = ''
                            SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] ' 
                            SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[‡Œv‹àŠz]       =   TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz]           =   TMP_“`•[ŠOÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + '                                      + TMP_“`•[“àÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + '                                      + TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                            SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                            SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                            SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                            SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                            SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 1'
                            --SQLÀs
                            SET @strParam = ''
                            SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                            SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                            SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                            SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                            EXECUTE sp_executesql @strSQL, @strParam
                            , @createDateTime = @varCreateDateTime
                            , @aspitID        = @varAspitId
                            , @kigyoCode      = @numKigyoCode
                            , @shiiresakiCode = @numShiiresakiCode
                            SET @errorCode = @@error
                            IF @errorCode <> 0 GOTO Error_Back

                        END

                    END

                END

            END

            /*--------------------------------------------------------------------------------
             * yVÅ—¦z‚Ìˆ— ¦ŒvZ•û–@‹æ•ª‚ª‹ŒŒvZ•û–@ˆÈŠO‚Ì‚İÀ{
             *--------------------------------------------------------------------------------*/
            IF @numOutTaxCalculationKubun = 2 OR 
               @numOutTaxCalculationKubun = 3 OR
               @numOutTaxCalculationKubun = 4
            BEGIN

                BEGIN --i‚PjŒ»sWŒvƒ[ƒN‚ğ“o˜^

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv]'
                    SET @strSQL = @strSQL + '     ( [ì¬“ú] '
                    SET @strSQL = @strSQL + '     , [AspitID] '
                    SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                    SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                    SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                    SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                    SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                    SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '                
                    SET @strSQL = @strSQL + '     ) '
                    SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•ÜCD] AS “X•ÜCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[•”–åCD] AS •”–åCD '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[d“üæ‰c‹ÆŠCD] AS d“üæ‰c‹ÆŠCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[’ ‡d“üæCD] AS ’ ‡d“üæCD '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '                
                    SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK)'
                    SET @strSQL = @strSQL + ' INNER JOIN'
                    SET @strSQL = @strSQL + '       (SELECT [S_d“ü“`•[HF].[Šé‹ÆCD] '

                    --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                    SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                 --Šé‹Æ¿‹’PˆÊ
                                                 WHEN 0 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --“X•Ü¿‹’PˆÊ
                                                 WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD], 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --‰c‹ÆŠ¿‹’PˆÊ
                                                 WHEN 4 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 5 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                 --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 6 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                 --’ ‡d“üæ¿‹’PˆÊ
                                                 WHEN 9 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) AS [’ ‡d“üæCD], 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                 ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD], 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                             END 

                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD] '
                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]                      ) AS “X•Ü“`•[‡Œv‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]                  ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]     ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]                ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]   ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]               ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]  ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]  ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz]             ) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]             ) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]                          ) AS “`•[‡Œv‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]                      ) AS “`•[ŠOÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]         ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]         ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]                    ) AS “`•[ŠOÅÁ”ïÅ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]       ) AS “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]       ) AS “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz]                   ) AS “`•[“àÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]      ) AS “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]      ) AS “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz]                 ) AS “`•[“àÅÁ”ïÅ‹àŠz'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]    ) AS “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ) AS “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]                 ) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '          FROM [S_d“ü“`•[HF] WITH (NOLOCK) '
                    IF @numInTaxCalculationKubun = 4
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 5
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 6
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                    END
                    IF @numInTaxCalculationKubun = 9
                    BEGIN
                        SET @strSQL = @strSQL + '        LEFT JOIN'
                        SET @strSQL = @strSQL + '             [S_Ä°Î°”­’“`•[•t‰Áî•ñHF] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + '          ON [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                        SET @strSQL = @strSQL + '         AND [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                    END
                    SET @strSQL = @strSQL + '          LEFT JOIN'
                    SET @strSQL = @strSQL + '               [S_d“ü“`•[»ÌŞHF]  WITH (NOLOCK) '    
                    SET @strSQL = @strSQL + '            ON [S_d“ü“`•[HF].[Šé‹ÆCD]       = [S_d“ü“`•[»ÌŞHF].[Šé‹ÆCD] '  
                    SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[»ÌŞHF].[Šé‹Æ“`•[”Ô†] '  
                    SET @strSQL = @strSQL + '         WHERE [S_d“ü“`•[HF].[Šé‹ÆCD]       = @kigyoCode  '
                    SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[d“üæCD] = @shiiresakiCode  '
                    IF @bitSeikyuRenkeiFlag = 1
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2  '
                    SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[x•¥‹æ•ª] = 0  '
                    SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş] = 0  '
                    SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[¸Zd“ü“ú] BETWEEN @getsudoStartDay AND @getsudoEndDay  '
                    SET @strSQL = @strSQL + '         GROUP BY'
                    SET @strSQL = @strSQL + '            [S_d“ü“`•[HF].[Šé‹ÆCD]'

                    --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                    SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                 --Šé‹Æ¿‹’PˆÊ
                                                 WHEN 0 THEN ' '
                                                 --“X•Ü¿‹’PˆÊ
                                                 WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD] '
                                                 --‰c‹ÆŠ¿‹’PˆÊ
                                                 WHEN 4 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) '
                                                 --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 5 THEN ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                 --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                 WHEN 6 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) ' + 
												             ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                 --’ ‡d“üæ¿‹’PˆÊ
                                                 WHEN 9 THEN ', IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) '
                                                 --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                 ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD] '
                                             END 

                    SET @strSQL = @strSQL + '          , [S_d“ü“`•[HF].[d“üæCD]'
                    SET @strSQL = @strSQL + '          , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                    SET @strSQL = @strSQL + '          , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '          , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '       ) AS  d“ü“`•[ '
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]       = d“ü“`•[.[Šé‹ÆCD]  '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = d“ü“`•[.[d“üæCD] '
                    SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]     = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @newTaxStartDate   varchar(10)'
                    SET @strParam = @strParam + ', @oldTaxRate        money'
                    SET @strParam = @strParam + ', @newTaxRate        money'
                    SET @strParam = @strParam + ', @oldReducedTaxRate money'
                    SET @strParam = @strParam + ', @newReducedTaxRate money'
                    SET @strParam = @strParam + ', @createDateTime    nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID           nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode         numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode    numeric(8)'
                    SET @strParam = @strParam + ', @getsudoStartDay   varchar(10)'
                    SET @strParam = @strParam + ', @getsudoEndDay     varchar(10)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @newTaxStartDate   = @vcrReducedTaxStartDate
                    , @oldTaxRate        = @monOldTaxRate
                    , @newTaxRate        = @monNewTaxRate
                    , @oldReducedTaxRate = @monOldReducedTaxRate
                    , @newReducedTaxRate = @monNewReducedTaxRate
                    , @createDateTime    = @varCreateDateTime
                    , @aspitID           = @varAspitId
                    , @kigyoCode         = @numKigyoCode
                    , @shiiresakiCode    = @numShiiresakiCode
                    , @getsudoStartDay   = @varGetsudoStartDay
                    , @getsudoEndDay     = @varGetsudoEndDay
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

                --OUT_Á”ïÅŒvZ•û–@‹æ•ª‚É‚æ‚Á‚Ä“o˜^“à—e‚ğ•Ï‚¦‚é
                --‹ŒÁ”ïÅŒvZEŒyŒ¸Å—¦ŠJnŒã
                IF @numOutTaxCalculationKubun = 2 
                BEGIN

                    BEGIN --i‚QjÄŒvZƒ[ƒN‚ğ“o˜^i‹ŒŒvZ•û–@j

                        SET @strSQL = ''
                        SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ]'
                        SET @strSQL = @strSQL + '     ( [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     ) '
                        SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•ÜCD] AS “X•ÜCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[•”–åCD] AS •”–åCD '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[d“üæ‰c‹ÆŠCD] AS d“üæ‰c‹ÆŠCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[’ ‡d“üæCD] AS ’ ‡d“üæCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '                
                        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + ' INNER JOIN'
                        SET @strSQL = @strSQL + '       (SELECT [S_d“ü“`•[HF].[Šé‹ÆCD] '

                        --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                        SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                     --Šé‹Æ¿‹’PˆÊ
                                                     WHEN 0 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --“X•Ü¿‹’PˆÊ
                                                     WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD], 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --‰c‹ÆŠ¿‹’PˆÊ
                                                     WHEN 4 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 5 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                     --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 6 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                     --’ ‡d“üæ¿‹’PˆÊ
                                                     WHEN 9 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) AS [’ ‡d“üæCD], 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                     ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD], 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 END 

                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN                                       [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 AND [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN                                       [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                        SET @strSQL = @strSQL + '          FROM [S_d“ü“`•[HF] WITH (NOLOCK) '
                        IF @numInTaxCalculationKubun = 4
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 5
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 6
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 9
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [S_Ä°Î°”­’“`•[•t‰Áî•ñHF] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                        END
                        SET @strSQL = @strSQL + '          LEFT JOIN'
                        SET @strSQL = @strSQL + '               [S_d“ü“`•[»ÌŞHF] WITH (NOLOCK) '    
                        SET @strSQL = @strSQL + '            ON [S_d“ü“`•[»ÌŞHF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD] '  
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[»ÌŞHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '
                        SET @strSQL = @strSQL + '          LEFT JOIN'
                        SET @strSQL = @strSQL + '               [S_d“ü“`•[MF] WITH (NOLOCK) '    
                        SET @strSQL = @strSQL + '            ON [S_d“ü“`•[MF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD]'  
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[MF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '  
                        SET @strSQL = @strSQL + '         WHERE [S_d“ü“`•[HF].[Šé‹ÆCD] = @kigyoCode  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[d“üæCD] = @shiiresakiCode  '
                        IF @bitSeikyuRenkeiFlag = 1
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[x•¥‹æ•ª] = 0  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş] = 0  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[¸Zd“ü“ú] BETWEEN @getsudoStartDay AND @getsudoEndDay  '
                        SET @strSQL = @strSQL + '         GROUP BY'
                        SET @strSQL = @strSQL + '               [S_d“ü“`•[HF].[Šé‹ÆCD]'

                        --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                        SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                     --Šé‹Æ¿‹’PˆÊ
                                                     WHEN 0 THEN ' '
                                                     --“X•Ü¿‹’PˆÊ
                                                     WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD] '
                                                     --‰c‹ÆŠ¿‹’PˆÊ
                                                     WHEN 4 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) '
                                                     --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 5 THEN ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                     --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 6 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) ' +
													             ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                     --’ ‡d“üæ¿‹’PˆÊ
                                                     WHEN 9 THEN ', IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) '
                                                     --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                     ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD] '
                                                 END 

                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '       ) AS d“ü“`•['
                        SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = d“ü“`•[.[Šé‹ÆCD]  '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = d“ü“`•[.[d“üæCD] '
                        SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                        --SQLÀs
                        SET @strParam = ''
                        SET @strParam = @strParam + '  @newTaxStartDate   varchar(10)'
                        SET @strParam = @strParam + ', @oldTaxRate        money'
                        SET @strParam = @strParam + ', @newTaxRate        money'
                        SET @strParam = @strParam + ', @oldReducedTaxRate money'
                        SET @strParam = @strParam + ', @newReducedTaxRate money'
                        SET @strParam = @strParam + ', @createDateTime    nvarchar(26)'
                        SET @strParam = @strParam + ', @aspitID           nvarchar(60)'
                        SET @strParam = @strParam + ', @kigyoCode         numeric(8)'
                        SET @strParam = @strParam + ', @shiiresakiCode    numeric(8)'
                        SET @strParam = @strParam + ', @getsudoStartDay   varchar(10)'
                        SET @strParam = @strParam + ', @getsudoEndDay     varchar(10)'
                        EXECUTE sp_executesql @strSQL, @strParam
                        , @newTaxStartDate   = @vcrReducedTaxStartDate
                        , @oldTaxRate        = @monOldTaxRate
                        , @newTaxRate        = @monNewTaxRate
                        , @oldReducedTaxRate = @monOldReducedTaxRate
                        , @newReducedTaxRate = @monNewReducedTaxRate
                        , @createDateTime    = @varCreateDateTime
                        , @aspitID           = @varAspitId
                        , @kigyoCode         = @numKigyoCode
                        , @shiiresakiCode    = @numShiiresakiCode
                        , @getsudoStartDay   = @varGetsudoStartDay
                        , @getsudoEndDay     = @varGetsudoEndDay
                        SET @errorCode = @@error
                        IF @errorCode <> 0 GOTO Error_Back

                    END

                END

                --ŒyŒ¸Å—¦ŠJnˆÈ~
                IF @numOutTaxCalculationKubun = 3 OR
                   @numOutTaxCalculationKubun = 4
                BEGIN

                    BEGIN --‰‚ß‚ÉÄWŒv—v”Û‚ğ”»’è‚·‚é

                        SET @strSQL = ''
                        SET @strSQL = @strSQL + 'SELECT @dataCount = COUNT([TMP_Šé‹ÆCD]) '
                        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] WITH(NOLOCK)'
                        SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                        SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                        SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                        SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                        SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 0'
                        IF @numOutTaxCalculationKubun = 3 
                            SET @strSQL = @strSQL + '   AND ([TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] <> 0 OR [TMP_“`•[“àÅ‘ÎÛ‹àŠz] <> 0) '
                        IF @numOutTaxCalculationKubun = 4 
                            SET @strSQL = @strSQL + '   AND ([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] <> 0 OR [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] <> 0) '
                        --SQLÀs
                        SET @strParam = ''
                        SET @strParam = @strParam + '  @dataCount      int OUTPUT'
                        SET @strParam = @strParam + ', @createDateTime nvarchar(26)'
                        SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                        SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                        SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                        EXECUTE sp_executesql @strSQL, @strParam
                        , @dataCount      = @intDataCount OUTPUT
                        , @createDateTime = @varCreateDateTime
                        , @aspitID        = @varAspitId
                        , @kigyoCode      = @numKigyoCode
                        , @shiiresakiCode = @numShiiresakiCode
                        SET @errorCode = @@error
                        IF @errorCode <> 0 GOTO Error_Back

                    END

                    --ƒŒƒR[ƒh‚ª‘¶İ‚µ‚½ê‡@ÄWŒv‚ğs‚¤
                    IF @intDataCount > 0 
                    BEGIN --i‚QjÄŒvZƒ[ƒN‚ğ“o˜^iƒCƒ“ƒ{ƒCƒX‘Î‰EÄWŒv‚·‚éê‡j

                        SET @strSQL = ''
                        SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ]'
                        SET @strSQL = @strSQL + '     ( [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 3  
                        BEGIN
                            SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        END

                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 4  
                        BEGIN
                            SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        END

                        SET @strSQL = @strSQL + '     ) '
                        SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•ÜCD] AS “X•ÜCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[•”–åCD] AS •”–åCD '
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[d“üæ‰c‹ÆŠCD] AS d“üæ‰c‹ÆŠCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[’ ‡d“üæCD] AS ’ ‡d“üæCD '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[Á”ïÅ—¦_ŒyŒ¸] '    
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '

                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 3  
                        BEGIN
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        END
                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 4  
                        BEGIN
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                            SET @strSQL = @strSQL + '     , d“ü“`•[.[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        END

                        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + ' INNER JOIN'
                        SET @strSQL = @strSQL + '       (SELECT [S_d“ü“`•[HF].[Šé‹ÆCD] '

                        --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                        SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                     --Šé‹Æ¿‹’PˆÊ
                                                     WHEN 0 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --“X•Ü¿‹’PˆÊ
                                                     WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD], 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --‰c‹ÆŠ¿‹’PˆÊ
                                                     WHEN 4 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 5 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                     --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 6 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) AS [d“üæ‰c‹ÆŠCD], 0 AS [’ ‡d“üæCD]                                                   , IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) AS [FCµ°Å°Šé‹ÆCD] '
                                                     --’ ‡d“üæ¿‹’PˆÊ
                                                     WHEN 9 THEN ', 0 AS [“X•ÜCD]          , 0 AS [•”–åCD]          , 0 AS [d“üæ‰c‹ÆŠCD]                                         , IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) AS [’ ‡d“üæCD], 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                     --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                     ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD], 0 AS [d“üæ‰c‹ÆŠCD]                                         , 0 AS [’ ‡d“üæCD]                                                   , 0 AS [FCµ°Å°Šé‹ÆCD] '
                                                 END 

                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz] ELSE 0 END)) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                        SET @strSQL = @strSQL + '             , SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 2  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]     ELSE 0 END)) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  3FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅ”²Ïã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 3  
                        BEGIN
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN 0 '
                            SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '         (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '               WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN 0 '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ' 
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN 0 '
                            SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '         (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '               WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN 0 '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        END
                        --W_Á”ïÅŒvZ_”ƒŠ|’÷.OUT_Á”ïÅŒvZ•û–@‹æ•ª  4FƒCƒ“ƒ{ƒCƒX‘Î‰ŒvZ•û–@iÅÏã‚°j@‚Ìê‡
                        IF @numOutTaxCalculationKubun = 4  
                        BEGIN
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN 0 '
                            SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '         (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[“X•Üd“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[“X•ÜÅ”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '               WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN 0 '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ' 
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '        (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN 0 '
                            SET @strSQL = @strSQL + '              WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                            SET @strSQL = @strSQL + '   ,SUM(CASE WHEN [“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * '
                            SET @strSQL = @strSQL + '         (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 0 THEN  '
                            SET @strSQL = @strSQL + '              (CASE WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 0  THEN  [S_d“ü“`•[MF].[d“ü‹àŠz]  '
                            SET @strSQL = @strSQL + '                    WHEN [S_d“ü“`•[MF].[Á”ïÅ‹æ•ª] = 1  THEN  dbo.fn_‹àŠzŒvZ_®”’[”ˆ—(([S_d“ü“`•[MF].[Å”²’P‰¿] * [S_d“ü“`•[MF].[d“ü”—Ê]),@sumRoundKeta,@sumRoundMethodKbn)  '
                            SET @strSQL = @strSQL + '                    ELSE 0  '
                            SET @strSQL = @strSQL + '               END) '
                            SET @strSQL = @strSQL + '               WHEN [S_d“ü“`•[MF].[Á”ïÅ—¦‹æ•ª] = 1 THEN 0 '
                            SET @strSQL = @strSQL + '         END) '
                            SET @strSQL = @strSQL + '    ) AS “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                        END
                        SET @strSQL = @strSQL + '          FROM [S_d“ü“`•[HF] WITH (NOLOCK) '
                        IF @numInTaxCalculationKubun = 4
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 5
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 6
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
                            SET @strSQL = @strSQL + '         AND [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [M_“X•Ü] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [M_“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [M_“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
                        END
                        IF @numInTaxCalculationKubun = 9
                        BEGIN
                            SET @strSQL = @strSQL + '        LEFT JOIN'
                            SET @strSQL = @strSQL + '             [S_Ä°Î°”­’“`•[•t‰Áî•ñHF] WITH (NOLOCK)'
                            SET @strSQL = @strSQL + '          ON [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
                            SET @strSQL = @strSQL + '         AND [S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
                        END
                        SET @strSQL = @strSQL + '          LEFT JOIN [S_d“ü“`•[»ÌŞHF] WITH (NOLOCK) '    
                        SET @strSQL = @strSQL + '            ON [S_d“ü“`•[»ÌŞHF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD] '  
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[»ÌŞHF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '  
                        SET @strSQL = @strSQL + '          LEFT JOIN [S_d“ü“`•[MF] WITH (NOLOCK) '    
                        SET @strSQL = @strSQL + '            ON [S_d“ü“`•[MF].[Šé‹ÆCD]       = [S_d“ü“`•[HF].[Šé‹ÆCD] '  
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[MF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†] '  
                        SET @strSQL = @strSQL + '         WHERE [S_d“ü“`•[HF].[Šé‹ÆCD] = @kigyoCode  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[d“üæCD] = @shiiresakiCode  '
                        IF @bitSeikyuRenkeiFlag = 1
                            SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[x•¥‹æ•ª] = 0  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş] = 0  '
                        SET @strSQL = @strSQL + '           AND [S_d“ü“`•[HF].[¸Zd“ü“ú] BETWEEN @getsudoStartDay AND @getsudoEndDay  '
                        SET @strSQL = @strSQL + '         GROUP BY'
                        SET @strSQL = @strSQL + '               [S_d“ü“`•[HF].[Šé‹ÆCD]'

                        --Á”ïÅŒvZ‹æ•ª–ˆ‚ÉWŒv’PˆÊ‚ğİ’è
                        SET @strSQL = @strSQL + CASE @numInTaxCalculationKubun
                                                     --Šé‹Æ¿‹’PˆÊ
                                                     WHEN 0 THEN ' '
                                                     --“X•Ü¿‹’PˆÊ
                                                     WHEN 2 THEN ', [S_d“ü“`•[HF].[“X•ÜCD] '
                                                     --‰c‹ÆŠ¿‹’PˆÊ
                                                     WHEN 4 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) '
                                                     --FCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 5 THEN ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                     --‰c‹ÆŠEFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ
                                                     WHEN 6 THEN ', IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0) ' + 
													             ', IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0) '
                                                     --’ ‡d“üæ¿‹’PˆÊ
                                                     WHEN 9 THEN ', IsNull([S_Ä°Î°”­’“`•[•t‰Áî•ñHF].[’ ‡d“üæCD], 0) '
                                                     --“`•[’PˆÊA•”–å¿‹’PˆÊ
                                                     ELSE        ', [S_d“ü“`•[HF].[“X•ÜCD], [S_d“ü“`•[HF].[•”–åCD] '
                                                 END 

                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[d“üæCD]'
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[HF].[‹ŒÅ—¦ƒtƒ‰ƒO]'
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '             , [S_d“ü“`•[»ÌŞHF].[Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '       ) AS  d“ü“`•[  '
                        SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = d“ü“`•[.[Šé‹ÆCD]  '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = d“ü“`•[.[d“üæCD] '
                        SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                        --SQLÀs
                        SET @strParam = ''
                        SET @strParam = @strParam + '  @newTaxStartDate   varchar(10)'
                        SET @strParam = @strParam + ', @oldTaxRate        money'
                        SET @strParam = @strParam + ', @newTaxRate        money'
                        SET @strParam = @strParam + ', @oldReducedTaxRate money'
                        SET @strParam = @strParam + ', @newReducedTaxRate money'
                        SET @strParam = @strParam + ', @createDateTime    nvarchar(26)'
                        SET @strParam = @strParam + ', @aspitID           nvarchar(60)'
                        SET @strParam = @strParam + ', @kigyoCode         numeric(8)'
                        SET @strParam = @strParam + ', @shiiresakiCode    numeric(8)'
                        SET @strParam = @strParam + ', @getsudoStartDay   varchar(10)'
                        SET @strParam = @strParam + ', @getsudoEndDay     varchar(10)'
                        SET @strParam = @strParam + ', @sumRoundKeta      numeric(1,0)'
                        SET @strParam = @strParam + ', @sumRoundMethodKbn numeric(1,0)'
                        EXECUTE sp_executesql @strSQL, @strParam
                        , @newTaxStartDate   = @vcrReducedTaxStartDate
                        , @oldTaxRate        = @monOldTaxRate
                        , @newTaxRate        = @monNewTaxRate
                        , @oldReducedTaxRate = @monOldReducedTaxRate
                        , @newReducedTaxRate = @monNewReducedTaxRate
                        , @createDateTime    = @varCreateDateTime
                        , @aspitID           = @varAspitId
                        , @kigyoCode         = @numKigyoCode
                        , @shiiresakiCode    = @numShiiresakiCode
                        , @getsudoStartDay   = @varGetsudoStartDay
                        , @getsudoEndDay     = @varGetsudoEndDay
                        , @sumRoundMethodKbn = @numSumRoundMethodKbn
                        , @sumRoundKeta      = @numSumRoundKeta
                        SET @errorCode = @@error
                        IF @errorCode <> 0 GOTO Error_Back

                    END
                    ELSE
                    BEGIN --i‚QjÄŒvZƒ[ƒN‚ğ“o˜^iƒCƒ“ƒ{ƒCƒX‘Î‰EÄWŒv‚µ‚È‚¢ê‡j

                        SET @strSQL = ''
                        SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ]'
                        SET @strSQL = @strSQL + '     ( [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     ) '
                        SET @strSQL = @strSQL + 'SELECT [ì¬“ú] '
                        SET @strSQL = @strSQL + '     , [AspitID] '
                        SET @strSQL = @strSQL + '     , [TMP_Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '     , [TMP_•”–åCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_d“üæ‰c‹ÆŠCD] '
                        SET @strSQL = @strSQL + '     , [TMP_’ ‡d“üæCD] '
                        SET @strSQL = @strSQL + '     , [TMP_FCµ°Å°Šé‹ÆCD] '
                        SET @strSQL = @strSQL + '     , [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦] '
                        SET @strSQL = @strSQL + '     , [TMP_Á”ïÅ—¦_ŒyŒ¸] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                        SET @strSQL = @strSQL + '     , [TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                        SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] WITH (NOLOCK)'
                        SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                        SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                        SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                        SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                        SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 0'
                        --SQLÀs
                        SET @strParam = ''
                        SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                        SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                        SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                        SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                        EXECUTE sp_executesql @strSQL, @strParam
                        , @createDateTime = @varCreateDateTime
                        , @aspitID        = @varAspitId
                        , @kigyoCode      = @numKigyoCode
                        , @shiiresakiCode = @numShiiresakiCode
                        SET @errorCode = @@error
                        IF @errorCode <> 0 GOTO Error_Back

                    END

                END

                BEGIN --i‚RjÁ”ïÅ‚ÌÄŒvZ‚ğs‚¤

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] ' 
                    IF @numTaxKubun = 0
                    BEGIN --Á”ïÅ‹æ•ª‚ªŠOÅ‚Ìê‡AÁ”ïÅŒvZ‚ğÀ{
                        SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ], [TMP_Á”ïÅ—¦]     , 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ], [TMP_Á”ïÅ—¦_ŒyŒ¸], 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ], [TMP_Á”ïÅ—¦]     , 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ], [TMP_Á”ïÅ—¦_ŒyŒ¸], 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]    , [TMP_Á”ïÅ—¦]     , 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    , [TMP_Á”ïÅ—¦_ŒyŒ¸], 0, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]    , [TMP_Á”ïÅ—¦]     , 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     = dbo.fn_‹àŠzŒvZ_Á”ïÅŠzæ“¾([TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    , [TMP_Á”ïÅ—¦_ŒyŒ¸], 1, @taxRoundKeta, @taxRoundMethodKbn, @newMethodStartDate, @baseDate)'
                    END
                    ELSE
                    BEGIN --Á”ïÅ‹æ•ª‚ª“àÅ‚Ü‚½‚Í”ñ‰ÛÅ‚Ìê‡AÁ”ïÅ‚Í"0"ŒÅ’èi“àÅ‚Ìê‡‚à"0"‚Æ‚·‚é‚Ì‚Í‹Œd—l‚ğˆø‚«Œp‚¬j
                        SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]     = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]     = 0'
                        SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     = 0'
                    END
                    SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                    SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                    SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 0'
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @taxRoundKeta       numeric(1)'
                    SET @strParam = @strParam + ', @taxRoundMethodKbn  numeric(1)'
                    SET @strParam = @strParam + ', @newMethodStartDate varchar(10)'
                    SET @strParam = @strParam + ', @baseDate           varchar(10)'
                    SET @strParam = @strParam + ', @createDateTime     nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID            nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode          numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode     numeric(8)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @taxRoundKeta       = @numTaxRoundKeta
                    , @taxRoundMethodKbn  = @numTaxRoundMethodKbn
                    , @newMethodStartDate = @varNewMethodStartDate
                    , @baseDate           = @varGetsudoEndDay
                    , @createDateTime     = @varCreateDateTime
                    , @aspitID            = @varAspitId
                    , @kigyoCode          = @numKigyoCode
                    , @shiiresakiCode     = @numShiiresakiCode
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

                BEGIN --i‚SjÄŒvZƒ[ƒN“à‚ÌWŒvŒvZ

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] ' 
                    SET @strSQL = @strSQL + '   SET [TMP_“X•Ü“`•[‡Œv‹àŠz]       =   TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]   =   TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] =   TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]   =   TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] =   TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“`•[‡Œv‹àŠz]           =   TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz'
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]       =   TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]     =   TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅ‘ÎÛ‹àŠz]       =   TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '     , [TMP_“`•[“àÅÁ”ïÅ‹àŠz]     =   TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + '                                      + TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                    SET @strSQL = @strSQL + ' WHERE [ì¬“ú]         = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [AspitID]          = @aspitID '
                    SET @strSQL = @strSQL + '   AND [TMP_Šé‹ÆCD]       = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [TMP_d“üæCD]     = @shiiresakiCode '
                    SET @strSQL = @strSQL + '   AND [TMP_‹ŒÅ—¦ƒtƒ‰ƒO] = 0'
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @createDateTime = @varCreateDateTime
                    , @aspitID        = @varAspitId
                    , @kigyoCode      = @numKigyoCode
                    , @shiiresakiCode = @numShiiresakiCode
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

            END
            
            
            /*--------------------------------------------------------------------------------
             * CTRL05@’²®“`•[ƒ[ƒNƒe[ƒuƒ‹‚ğ“o˜^
             *--------------------------------------------------------------------------------*/
            --“`•[’PˆÊˆÈŠO‚Ìê‡‚Ì‚İ’²®“`•[“o˜^‚ğs‚¤
            IF @numInTaxCalculationKubun <> 1
            BEGIN

                BEGIN --i‚Pj@’²®“`•[ƒ[ƒNƒe[ƒuƒ‹‚ğ“o˜^

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'INSERT INTO [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF] ( '
                    SET @strSQL = @strSQL + '    [ì¬“ú] '
                    SET @strSQL = @strSQL + '   ,[AspitID] '
                    SET @strSQL = @strSQL + '   ,[OUT_Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•ÜCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_•”–åCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_‰È–ÚCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_d“üæCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_d“üæ‰c‹ÆŠCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_’ ‡d“üæCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '   ,[OUT_‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '   ,[OUT_¸Zd“ü“ú] '
                    SET @strSQL = @strSQL + '   ,[OUT_Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '   ,[OUT_Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[‡Œv‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅÁ”ïÅ‹àŠz] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
                    SET @strSQL = @strSQL + '   ,[OUT_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '
                    SET @strSQL = @strSQL + ') '
                    SET @strSQL = @strSQL + 'SELECT [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Šé‹ÆCD] '     
                    IF @numInTaxCalculationKubun = 0
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í“X•Ü] '
                    ELSE IF @numInTaxCalculationKubun = 4
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD = 0 '
                        SET @strSQL = @strSQL + '            THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                    FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                   WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                     AND NOT EXISTS '
                        SET @strSQL = @strSQL + '                         (SELECT * '
                        SET @strSQL = @strSQL + '                            FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                           WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                             AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                             AND M_d“üæ‰c‹ÆŠİ’è.“X•ÜCD = M_“X•Ü.“X•ÜCD'
                        SET @strSQL = @strSQL + '                             AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD <> 0'
                        SET @strSQL = @strSQL + '                         )'
                        SET @strSQL = @strSQL + '                 ) '
                        SET @strSQL = @strSQL + '            ELSE (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                    FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                   WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                     AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                     AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD'
                        SET @strSQL = @strSQL + '                 ) '
                        SET @strSQL = @strSQL + '         END AS “X•ÜCD '
                    END
                    ELSE IF @numInTaxCalculationKubun = 5
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_FCµ°Å°Šé‹ÆCD = 0 '
                        SET @strSQL = @strSQL + '            THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                    FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                   WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                     AND IsNull(FCµ°Å°Šé‹ÆCD, 0) = 0 '
                        SET @strSQL = @strSQL + '                 ) '
                        SET @strSQL = @strSQL + '            ELSE (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                    FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                   WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                     AND FCµ°Å°Šé‹ÆCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_FCµ°Å°Šé‹ÆCD '
                        SET @strSQL = @strSQL + '                 ) '
                        SET @strSQL = @strSQL + '         END AS “X•ÜCD '
                    END
                    ELSE IF @numInTaxCalculationKubun = 6
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_FCµ°Å°Šé‹ÆCD = 0 '
                        SET @strSQL = @strSQL + '            THEN CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD = 0 '
                        SET @strSQL = @strSQL + '                      THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                               AND IsNull(FCµ°Å°Šé‹ÆCD, 0) = 0 '
                        SET @strSQL = @strSQL + '                               AND NOT EXISTS '
                        SET @strSQL = @strSQL + '                                  (SELECT * '
                        SET @strSQL = @strSQL + '                                     FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                                    WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.“X•ÜCD = M_“X•Ü.“X•ÜCD'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD <> 0'
                        SET @strSQL = @strSQL + '                                  )'
                        SET @strSQL = @strSQL + '                           ) '
                        SET @strSQL = @strSQL + '                      ELSE (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                               AND IsNull(FCµ°Å°Šé‹ÆCD, 0) = 0 '
                        SET @strSQL = @strSQL + '                               AND EXISTS '
                        SET @strSQL = @strSQL + '                                  (SELECT * '
                        SET @strSQL = @strSQL + '                                     FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                                    WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.“X•ÜCD = M_“X•Ü.“X•ÜCD'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD'
                        SET @strSQL = @strSQL + '                                  )'
                        SET @strSQL = @strSQL + '                            ) '
                        SET @strSQL = @strSQL + '                 END '
                        SET @strSQL = @strSQL + '            ELSE CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD = 0 '
                        SET @strSQL = @strSQL + '                      THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                               AND FCµ°Å°Šé‹ÆCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_FCµ°Å°Šé‹ÆCD '
                        SET @strSQL = @strSQL + '                               AND NOT EXISTS '
                        SET @strSQL = @strSQL + '                                  (SELECT * '
                        SET @strSQL = @strSQL + '                                     FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                                    WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.“X•ÜCD = M_“X•Ü.“X•ÜCD'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD <> 0'
                        SET @strSQL = @strSQL + '                                  )'
                        SET @strSQL = @strSQL + '                           ) '
                        SET @strSQL = @strSQL + '                      ELSE (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                               AND FCµ°Å°Šé‹ÆCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_FCµ°Å°Šé‹ÆCD '
                        SET @strSQL = @strSQL + '                               AND EXISTS '
                        SET @strSQL = @strSQL + '                                  (SELECT * '
                        SET @strSQL = @strSQL + '                                     FROM M_d“üæ‰c‹ÆŠİ’è WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                                    WHERE M_d“üæ‰c‹ÆŠİ’è.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.“X•ÜCD = M_“X•Ü.“X•ÜCD'
                        SET @strSQL = @strSQL + '                                      AND M_d“üæ‰c‹ÆŠİ’è.‰c‹ÆŠCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_d“üæ‰c‹ÆŠCD'
                        SET @strSQL = @strSQL + '                                  )'
                        SET @strSQL = @strSQL + '                            ) '
                        SET @strSQL = @strSQL + '                 END '
                        SET @strSQL = @strSQL + '         END AS “X•ÜCD '
                    END
                    ELSE IF  @numInTaxCalculationKubun = 9
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_’ ‡d“üæCD = 0 '
                        SET @strSQL = @strSQL + '            THEN CASE WHEN IsNull([W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í“X•Ü], 0) = 0'
                        SET @strSQL = @strSQL + '                      THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                           ) '
                        SET @strSQL = @strSQL + '                      ELSE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í“X•Ü] '
                        SET @strSQL = @strSQL + '                  END '
                        SET @strSQL = @strSQL + '            ELSE (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                    FROM M_Ä°Î°æˆø’ ‡æ“X•ÜŠÖ˜A WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                   WHERE M_Ä°Î°æˆø’ ‡æ“X•ÜŠÖ˜A.Šé‹ÆCD = @kigyoCode'
                        SET @strSQL = @strSQL + '                     AND M_Ä°Î°æˆø’ ‡æ“X•ÜŠÖ˜A.ƒ[ƒJ[d“üæCD = @shiiresakiCode'
                        SET @strSQL = @strSQL + '                     AND M_Ä°Î°æˆø’ ‡æ“X•ÜŠÖ˜A.’ ‡d“üæCD = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_’ ‡d“üæCD'
                        SET @strSQL = @strSQL + '                 ) '
                        SET @strSQL = @strSQL + '         END AS “X•ÜCD '
                    END
                    ELSE
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].TMP_“X•ÜCD = 0' 
                        SET @strSQL = @strSQL + '            THEN CASE WHEN IsNull([W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í“X•Ü], 0) = 0'
                        SET @strSQL = @strSQL + '                      THEN (SELECT MIN(“X•ÜCD) '
                        SET @strSQL = @strSQL + '                              FROM M_“X•Ü WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '                             WHERE Šé‹ÆCD = @kigyoCode '
                        SET @strSQL = @strSQL + '                           ) '
                        SET @strSQL = @strSQL + '                      ELSE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í“X•Ü] '
                        SET @strSQL = @strSQL + '                  END  '
                        SET @strSQL = @strSQL + '            ELSE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•ÜCD] '
                        SET @strSQL = @strSQL + '        END AS “X•ÜCD '
                    END
                    IF @numInTaxCalculationKubun = 0
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í•”–å] '     
                    ELSE
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_•”–åCD] '     
                    IF @numInTaxCalculationKubun IN (0, 2, 3, 4, 6)
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_MŠé‹Æd“üæ_’²®“`•[o—Í‰È–Ú] '     
                    ELSE
                        SET @strSQL = @strSQL + '     , NULL '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_d“üæCD] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_d“üæ‰c‹ÆŠCD] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_’ ‡d“üæCD] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[TMP_”ƒŠ|’÷Œ“xI—¹“ú] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Á”ïÅ—¦] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Á”ïÅ—¦_ŒyŒ¸] '        
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[‡Œv‹àŠz]                  - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[‡Œv‹àŠz] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]              - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] '     
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '      
                    IF @numTaxKubun = 0
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    ELSE
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_Á”ïÅŒvZ•û–@‹æ•ª] = 1'
                        SET @strSQL = @strSQL + '            THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] * -1 '
                        SET @strSQL = @strSQL + '            ELSE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] '
                        SET @strSQL = @strSQL + '        END '
                    END
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]                - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]   - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz]              - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '  
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]              - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[‡Œv‹àŠz]                        - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[‡Œv‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]                    - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]       - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]       - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '  
                    IF @numTaxKubun = 0
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] '
                    ELSE
                    BEGIN
                        SET @strSQL = @strSQL + '     , CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_Á”ïÅŒvZ•û–@‹æ•ª] = 1'
                        SET @strSQL = @strSQL + '            THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] * -1 '
                        SET @strSQL = @strSQL + '            ELSE [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] ' 
                        SET @strSQL = @strSQL + '        END '
                    END
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz]                - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅ‘ÎÛ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]   - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz]              - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅÁ”ïÅ‹àŠz] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '   
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]              - [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '   
                    SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] WITH (NOLOCK) ' 
                    SET @strSQL = @strSQL + ' INNER JOIN'
                    SET @strSQL = @strSQL + '       [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv]  WITH (NOLOCK) '    
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[ì¬“ú] '  
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[AspitID] '  
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Šé‹ÆCD] ' 
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_d“üæCD] '
                    SET @strSQL = @strSQL + ' INNER JOIN'
                    SET @strSQL = @strSQL + '       [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ]  WITH (NOLOCK) '    
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[ì¬“ú]           = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[ì¬“ú] '  
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[AspitID]            = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[AspitID] '  
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Šé‹ÆCD]         = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_Šé‹ÆCD] ' 
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_d“üæCD]       = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_d“üæCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_d“üæ‰c‹ÆŠCD] = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_d“üæ‰c‹ÆŠCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_’ ‡d“üæCD]   = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_’ ‡d“üæCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_FCµ°Å°Šé‹ÆCD]   = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_FCµ°Å°Šé‹ÆCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_“X•ÜCD]         = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_“X•ÜCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_•”–åCD]         = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_•”–åCD] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_‹ŒÅ—¦ƒtƒ‰ƒO]   = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_‹ŒÅ—¦ƒtƒ‰ƒO] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Á”ïÅ—¦]       = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_Á”ïÅ—¦] '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv].[TMP_Á”ïÅ—¦_ŒyŒ¸]  = [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ].[TMP_Á”ïÅ—¦_ŒyŒ¸] '
                    SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @createDateTime = @varCreateDateTime
                    , @aspitID        = @varAspitId
                    , @kigyoCode      = @numKigyoCode
                    , @shiiresakiCode = @numShiiresakiCode
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

                BEGIN --i‚Qj@’²®Šz‚ª"0"‚ÌƒŒƒR[ƒhíœ

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'DELETE '
                    SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF] '
                    SET @strSQL = @strSQL + ' WHERE [OUT_“X•Ü“`•[‡Œv‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[‡Œv‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅÁ”ïÅ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅÁ”ïÅ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '   AND [OUT_“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] = 0 '
                    SET @strSQL = @strSQL + '   AND [ì¬“ú]     = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [AspitID]      = @aspitID '
                    SET @strSQL = @strSQL + '   AND [OUT_Šé‹ÆCD]   = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [OUT_d“üæCD] = @shiiresakiCode '
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @createDateTime = @varCreateDateTime
                    , @aspitID        = @varAspitId
                    , @kigyoCode      = @numKigyoCode
                    , @shiiresakiCode = @numShiiresakiCode
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

                BEGIN --i‚Rj@‚»‚Ì‘¼€–Ú‚ÌXV

                    SET @strSQL = ''
                    SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF] ' 
                    SET @strSQL = @strSQL + '   SET [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[ì¬“ú] = [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[ì¬“ú]'
                    -- Á”ïÅŒvZ’PˆÊ‚ªŠé‹Æ¿‹’PˆÊ/“X•Ü¿‹’PˆÊ/•”–å¿‹’PˆÊ/‰c‹ÆŠ¿‹’PˆÊ/‰c‹ÆŠEFCµ°Å°Šé‹Æ¿‹’PˆÊˆÈŠO‚Ìê‡A‰È–ÚCD‚ğXV‚·‚é
                    IF @numInTaxCalculationKubun NOT IN (0, 2, 3, 4, 6) OR
                       @numInAdjustmentDenpyoKamoku = 0 -- ‘I‘ğ–³‚µ
                        SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_‰È–ÚCD] =  Å¬‰È–Ú.[‰È–ÚCD]'
                    --Á”ïÅŒvZ’PˆÊ‚ªŠé‹Æ¿‹’PˆÊi•”–å‘I‘ğ‚ ‚èj/•”–å¿‹’PˆÊ/FCƒI[ƒi[•”–å¿‹’PˆÊˆÈŠO‚Ìê‡A•”–åCD‚ğXV‚·‚é
                    IF NOT(@numInTaxCalculationKubun = 0 AND @numInAdjustmentDenpyoBumon <> 0) AND @numInTaxCalculationKubun <> 3
                        SET @strSQL = @strSQL + '    ,[W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_•”–åCD]         = IsNull(Å¬•”–å.[•”–åCD], 0)'
                    --Á”ïÅŒvZ’PˆÊ‚ª‰c‹ÆŠ’PˆÊ/‰c‹ÆŠEFCµ°Å°Šé‹Æ¿‹’PˆÊˆÈŠO‚Ìê‡Ad“üæ‰c‹ÆŠCD‚ğXV‚·‚é
                    IF @numInTaxCalculationKubun NOT IN (4, 6)
                        SET @strSQL = @strSQL + '    ,[W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_d“üæ‰c‹ÆŠCD] = IsNull([M_d“üæ‰c‹ÆŠİ’è].[‰c‹ÆŠCD], 0)'
                    --Á”ïÅŒvZ’PˆÊ‚ªFCƒI[ƒi[Šé‹Æ¿‹’PˆÊ/‰c‹ÆŠEFCµ°Å°Šé‹Æ¿‹’PˆÊˆÈŠO‚Ìê‡AFCµ°Å°Šé‹ÆCD‚ğXV‚·‚é
                    IF @numInTaxCalculationKubun NOT IN (5, 6)
                        SET @strSQL = @strSQL + '    ,[W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_FCµ°Å°Šé‹ÆCD] = IsNull([M_“X•Ü].[FCµ°Å°Šé‹ÆCD], 0)'
                    SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF] WITH (NOLOCK) '
                    -- ‰È–ÚCD
                    IF @numInTaxCalculationKubun NOT IN (0, 2, 3, 4, 6) OR
                       @numInAdjustmentDenpyoKamoku = 0 -- ‘I‘ğ–³‚µ
                    BEGIN
                    SET @strSQL = @strSQL + '  LEFT JOIN'
                    SET @strSQL = @strSQL + '       (SELECT Šé‹ÆCD '
                    SET @strSQL = @strSQL + '             , MIN([‰È–ÚCD]) AS ‰È–ÚCD '
                    SET @strSQL = @strSQL + '          FROM [M_‰È–Ú] WITH (NOLOCK) '
                    SET @strSQL = @strSQL + '         GROUP BY Šé‹ÆCD '
                    SET @strSQL = @strSQL + '       ) AS  Å¬‰È–Ú  '
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_Šé‹ÆCD] = Å¬‰È–Ú.[Šé‹ÆCD]  '
                    END
                    -- ‰c‹ÆŠCD
                    SET @strSQL = @strSQL + '  LEFT JOIN'
                    SET @strSQL = @strSQL + '       [M_d“üæ‰c‹ÆŠİ’è] WITH (NOLOCK)'
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_Šé‹ÆCD]   = [M_d“üæ‰c‹ÆŠİ’è].[Šé‹ÆCD]'
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_d“üæCD] = [M_d“üæ‰c‹ÆŠİ’è].[d“üæCD]'
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_“X•ÜCD]   = [M_d“üæ‰c‹ÆŠİ’è].[“X•ÜCD]'
                    -- •”–åCD
                    IF NOT(@numInTaxCalculationKubun = 0 AND @numInAdjustmentDenpyoBumon <> 0) AND @numInTaxCalculationKubun <> 3
                    BEGIN
                        SET @strSQL = @strSQL + '  LEFT JOIN'
                        SET @strSQL = @strSQL + '       (SELECT Šé‹ÆCD '
                        SET @strSQL = @strSQL + '             , “X•ÜCD'
                        SET @strSQL = @strSQL + '             , MIN([•”–åCD]) AS •”–åCD '
                        SET @strSQL = @strSQL + '          FROM [M_•”–å] WITH (NOLOCK) '
                        SET @strSQL = @strSQL + '         WHERE I—¹“ú•t >= @getsudoStartDay'
                        SET @strSQL = @strSQL + '         GROUP BY Šé‹ÆCD, “X•ÜCD '
                        SET @strSQL = @strSQL + '       ) AS  Å¬•”–å  '
                        SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_Šé‹ÆCD] = Å¬•”–å.[Šé‹ÆCD]  '
                        SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_“X•ÜCD] = Å¬•”–å.[“X•ÜCD]  '
                    END
                    SET @strSQL = @strSQL + '  LEFT JOIN '
                    SET @strSQL = @strSQL + '       [M_“X•Ü] WITH (NOLOCK)'
                    SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_Šé‹ÆCD] = [M_“X•Ü].[Šé‹ÆCD]'
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_“X•ÜCD] = [M_“X•Ü].[“X•ÜCD]'
                    SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[ì¬“ú]     = @createDateTime '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[AspitID]      = @aspitID '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_Šé‹ÆCD]   = @kigyoCode '
                    SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷_’²®“`•[HF].[OUT_d“üæCD] = @shiiresakiCode '
                    --SQLÀs
                    SET @strParam = ''
                    SET @strParam = @strParam + '  @createDateTime  nvarchar(26)'
                    SET @strParam = @strParam + ', @aspitID         nvarchar(60)'
                    SET @strParam = @strParam + ', @kigyoCode       numeric(8)'
                    SET @strParam = @strParam + ', @shiiresakiCode  numeric(8)'
                    SET @strParam = @strParam + ', @getsudoStartDay varchar(10)'
                    EXECUTE sp_executesql @strSQL, @strParam
                    , @createDateTime  = @varCreateDateTime
                    , @aspitID         = @varAspitId
                    , @kigyoCode       = @numKigyoCode
                    , @shiiresakiCode  = @numShiiresakiCode
                    , @getsudoStartDay =@varGetsudoStartDay
                    SET @errorCode = @@error
                    IF @errorCode <> 0 GOTO Error_Back

                END

            END


            /*--------------------------------------------------------------------------------
             * CTRL06@”ƒŠ|’÷ƒ[ƒNƒe[ƒuƒ‹‚ğ“o˜^iS_”ƒŠ|’÷F—pj 
             *--------------------------------------------------------------------------------*/

            BEGIN --i‚Pj”ƒŠ|’÷ƒ[ƒNƒe[ƒuƒ‹‚ğ“o˜^iS_”ƒŠ|’÷F—pj

                SET @strSQL = ''
                SET @strSQL = @strSQL + 'UPDATE [W_Á”ïÅŒvZ_”ƒŠ|’÷] ' 
                SET @strSQL = @strSQL + '   SET [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü‹àŠz]                      = IsNull(WK_ŒvZ.“–Œd“ü‹àŠz, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅ‘ÎÛ‹àŠz]              = IsNull(WK_ŒvZ.“–Œd“üŠOÅ‘ÎÛ‹àŠz, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“üŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“üŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = IsNull(WK_ŒvZ.“–Œd“üŠOÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅ‘ÎÛ‹àŠz]              = IsNull(WK_ŒvZ.“–Œd“ü“àÅ‘ÎÛ‹àŠz, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“ü“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“ü“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, 0) '
                SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = IsNull(WK_ŒvZ.“–Œd“ü“àÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ, 0) '
                IF @numOutTaxCalculationKubun = 1 AND @numTaxKubun <> 0 AND @numInTaxCalculationKubun <> 1
                BEGIN
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üÁ”ïÅ‹àŠz]                  = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz]              = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz]              = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = 0 '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = 0 '
                END
                ELSE
                BEGIN
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üÁ”ïÅ‹àŠz]                  = IsNull(WK_ŒvZ.“–Œd“üÁ”ïÅ‹àŠz, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz]              = IsNull(WK_ŒvZ.“–Œd“üŠOÅÁ”ïÅ‹àŠz, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“üŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“üŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“üŠOÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = IsNull(WK_ŒvZ.“–Œd“üŠOÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz]              = IsNull(WK_ŒvZ.“–Œd“ü“àÅÁ”ïÅ‹àŠz, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“ü“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] = IsNull(WK_ŒvZ.“–Œd“ü“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, 0) '
                    SET @strSQL = @strSQL + '     , [W_Á”ïÅŒvZ_”ƒŠ|’÷].[OUT_“–Œd“ü“àÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ]   = IsNull(WK_ŒvZ.“–Œd“ü“àÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ, 0) '
                END
                SET @strSQL = @strSQL + '  FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷] '
                SET @strSQL = @strSQL + '  LEFT JOIN'
                SET @strSQL = @strSQL + '       (SELECT [ì¬“ú] '
                SET @strSQL = @strSQL + '             , [AspitID] '
                SET @strSQL = @strSQL + '             , [TMP_Šé‹ÆCD] '
                SET @strSQL = @strSQL + '             , [TMP_d“üæCD] '
                SET @strSQL = @strSQL + '             , ISNULL(SUM([W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[‡Œv‹àŠz]                                                            ) ,0) AS “–Œd“ü‹àŠz '
                SET @strSQL = @strSQL + '             , ISNULL(SUM([W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz] + [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz]) ,0) AS “–Œd“üÁ”ïÅ‹àŠz '

                SET @strSQL = @strSQL + '             , ISNULL(SUM(                                                               [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]                          ) ,0) AS “–Œd“üŠOÅ‘ÎÛ‹àŠz '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]   ELSE 0 END) ,0) AS “–Œd“üŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   ELSE 0 END) ,0) AS “–Œd“üŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 1 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅ‘ÎÛ‹àŠz]                ELSE 0 END) ,0) AS “–Œd“üŠOÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ '

                SET @strSQL = @strSQL + '             , ISNULL(SUM(                                                               [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz]                          ) ,0) AS “–Œd“ü“àÅ‘ÎÛ‹àŠz '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]   ELSE 0 END) ,0) AS “–Œd“ü“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   ELSE 0 END) ,0) AS “–Œd“ü“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 1 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅ‘ÎÛ‹àŠz]                ELSE 0 END) ,0) AS “–Œd“ü“àÅ‘ÎÛ‹àŠz_‹ŒÅ—¦‘ÎÛ '

                SET @strSQL = @strSQL + '             , ISNULL(SUM(                                                               [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]                        ) ,0) AS “–Œd“üŠOÅÁ”ïÅ‹àŠz '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] ELSE 0 END) ,0) AS “–Œd“üŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] ELSE 0 END) ,0) AS “–Œd“üŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 1 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[ŠOÅÁ”ïÅ‹àŠz]              ELSE 0 END) ,0) AS “–Œd“üŠOÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ '

                SET @strSQL = @strSQL + '             , ISNULL(SUM(                                                               [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz]                        ) ,0) AS “–Œd“ü“àÅÁ”ïÅ‹àŠz '
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] ELSE 0 END) ,0) AS “–Œd“ü“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ'
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 0 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] ELSE 0 END) ,0) AS “–Œd“ü“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ'
                SET @strSQL = @strSQL + '             , ISNULL(SUM(CASE WHEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_‹ŒÅ—¦Ì×¸Ş] = 1 THEN [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ].[TMP_“`•[“àÅÁ”ïÅ‹àŠz]              ELSE 0 END) ,0) AS “–Œd“ü“àÅÁ”ïÅ‹àŠz_‹ŒÅ—¦‘ÎÛ'
                --“`•[’PˆÊŒvZ‚Ìê‡‚ÍŒ»sWŒv’lA‚»‚êˆÈŠO‚Ìê‡‚ÍÄŒvZ’l‚ğŒ³‚ÉXV
                IF @numInTaxCalculationKubun = 1
                    SET @strSQL = @strSQL + '          FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_Œ»sWŒv] AS [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ]'
                ELSE
                    SET @strSQL = @strSQL + '          FROM [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ_ÄŒvZ] AS [W_Á”ïÅŒvZ_”ƒŠ|’÷_ŒvZ]'
                SET @strSQL = @strSQL + '         WHERE [ì¬“ú]     = @createDateTime '
                SET @strSQL = @strSQL + '           AND [AspitID]      = @aspitID '
                SET @strSQL = @strSQL + '           AND [TMP_Šé‹ÆCD]   = @kigyoCode '
                SET @strSQL = @strSQL + '           AND [TMP_d“üæCD] = @shiiresakiCode '
                SET @strSQL = @strSQL + '         GROUP BY'
                SET @strSQL = @strSQL + '               [ì¬“ú]'
                SET @strSQL = @strSQL + '             , [AspitID]'
                SET @strSQL = @strSQL + '             , [TMP_Šé‹ÆCD]'
                SET @strSQL = @strSQL + '             , [TMP_d“üæCD] '
                SET @strSQL = @strSQL + '       ) AS WK_ŒvZ'
                SET @strSQL = @strSQL + '    ON [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = WK_ŒvZ.[ì¬“ú]'
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = WK_ŒvZ.[AspitID]'
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = WK_ŒvZ.[TMP_Šé‹ÆCD]'
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = WK_ŒvZ.[TMP_d“üæCD]'
                SET @strSQL = @strSQL + ' WHERE [W_Á”ïÅŒvZ_”ƒŠ|’÷].[ì¬“ú]    = @createDateTime '
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[AspitID]     = @aspitID '
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_Šé‹ÆCD]   = @kigyoCode '
                SET @strSQL = @strSQL + '   AND [W_Á”ïÅŒvZ_”ƒŠ|’÷].[IN_d“üæCD] = @shiiresakiCode '
                --SQLÀs
                SET @strParam = ''
                SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
                SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
                SET @strParam = @strParam + ', @kigyoCode      numeric(8)'
                SET @strParam = @strParam + ', @shiiresakiCode numeric(8)'
                EXECUTE sp_executesql @strSQL, @strParam
                , @createDateTime = @varCreateDateTime
                , @aspitID        = @varAspitId
                , @kigyoCode      = @numKigyoCode
                , @shiiresakiCode = @numShiiresakiCode
                SET @errorCode = @@error
                IF @errorCode <> 0 GOTO Error_Back

            END

            --Ÿƒf[ƒ^‚ğ“Ç‚İ‚İ 
            FETCH NEXT FROM csrKigyoShiiresakiCode 
                  INTO @numKigyoCode,
                       @numShiiresakiCode,
                       @numOutTaxCalculationKubun,
                       @numInAdjustmentDenpyoBumon,
                       @numInAdjustmentDenpyoKamoku,
                       @numInTaxCalculationKubun,
                       @numTaxRoundMethodKbn,
                       @numTaxRoundKeta,
                       @numSumRoundMethodKbn,
                       @numSumRoundKeta,
                       @varNewMethodStartDate,
                       @numTaxKubun,
                       @varGetsudoStartDay,
                       @varGetsudoEndDay
        END

    END

    --ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é
    Close csrKigyoShiiresakiCode

    --ƒJ[ƒ\ƒ‹‚ğíœ
    DEALLOCATE csrKigyoShiiresakiCode  

    --³íI—¹
    RETURN 0

/* ƒGƒ‰[ˆ— */
Error_Back:
    --ƒJ[ƒ\ƒ‹‚ªŠJ‚¢‚Ä‚¢‚ê‚Îíœ
    IF CURSOR_STATUS('loacl', 'csrKigyoShiiresakiCode') >= -1
        DEALLOCATE csrKigyoShiiresakiCode  

    --ƒGƒ‰[Œ´ˆö‚É‰‚¶‚½–ß‚è’l‚ğƒZƒbƒg
    IF @errorCode = 1205 RETURN 2003    --ƒfƒbƒhƒƒbƒN
    IF @errorCode = -2   RETURN 2002    --ƒ^ƒCƒ€ƒAƒEƒg
    RETURN 2001                         --‚»‚Ì‘¼ƒGƒ‰[
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
