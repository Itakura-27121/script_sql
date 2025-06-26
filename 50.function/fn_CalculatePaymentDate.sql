IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_CalculatePaymentDate]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_CalculatePaymentDate]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_CalculatePaymentDate](
     @numShiiresakiCode  AS numeric(8, 0)
    ,@numKigyoCode       AS numeric(8, 0)
    ,@varSeikyuGetsudo   AS varchar(7)
)
RETURNS varchar(10)
AS
/************************************************************************
 *  オブジェクト: [fn_CalculatePaymentDate]
 *  機能概要    : 対象年月の支払期日取得処理
 *  引数        : @numShiiresakiCode  : 仕入先CD（請求元CD）
 *              : @numKigyoCode       : 企業CD（請求先CD）
 *              : @varSeikyuGetsudo   : 請求年月
 *  戻り値      : 支払期日
 *  備考        : [M_企業仕入先]の[支払日]、[支払ｻｲﾄ]、[支払区分]から支払期日を算出する。
 *              : 請求年月から[支払ｻｲﾄ]か月経過後の[支払日]、ただし
 *              : [支払区分]＝1:休前日→土日祝祭日以外の平日になるまで前日方向にずらす
 *              : [支払区分]＝2:休後日→土日祝祭日以外の平日になるまで翌日方向にずらす
 *  更新履歴    : Rev 25.6.25   V2A9-1118 請求書システムへのマスタ同期対応(支払情報)（s-1368） by 伊藤
 ************************************************************************/
BEGIN
    DECLARE @numPayDay AS numeric(2, 0)
    DECLARE @numPaySite AS numeric(1, 0)
    DECLARE @numPayKubun AS numeric(1, 0)
    DECLARE @datePayKijitsu AS Date

    SELECT @numPayDay = [支払日]
          ,@numPaySite = [支払ｻｲﾄ]
          ,@numPayKubun = [支払区分]
    FROM [M_企業仕入先]
    WHERE [企業CD] = @numKigyoCode AND [仕入先CD] = @numShiiresakiCode;

    IF @numPayDay = 99
    BEGIN
        SET @datePayKijitsu = EOMONTH(DATEADD(MONTH, @numPaySite, CONVERT(DATE, @varSeikyuGetsudo + '/01')));
    END
    ELSE
    BEGIN
        SET @datePayKijitsu = DATEADD(MONTH, @numPaySite, CONVERT(DATE, @varSeikyuGetsudo + '/' + RIGHT('00' + CAST(@numPayDay AS NVARCHAR), 2)));
    END

    IF @numPayKubun = 1
    BEGIN
        WHILE DATEPART(WEEKDAY, @datePayKijitsu) IN (1,7) OR
              EXISTS (SELECT * FROM [M_祝祭日] WHERE [年月日] = @datePayKijitsu)
        BEGIN
            SET @datePayKijitsu = DATEADD(DAY, -1, @datePayKijitsu);
        END
    END
    ELSE IF @numPayKubun = 2
    BEGIN
        WHILE DATEPART(WEEKDAY, @datePayKijitsu) IN (1,7) OR 
              EXISTS (SELECT * FROM [M_祝祭日] WHERE [年月日] = @datePayKijitsu)
        BEGIN
            SET @datePayKijitsu = DATEADD(DAY, 1, @datePayKijitsu);
        END
    END

    RETURN @datePayKijitsu
END

GO
