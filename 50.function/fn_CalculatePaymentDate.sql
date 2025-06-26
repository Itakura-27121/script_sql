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
 *  備考        : 
 *  更新履歴    : Rev 25.6.25   V2A9-1118 請求書システムへのマスタ同期対応(支払情報)（s-1368） by 伊藤
 ************************************************************************/
BEGIN
    DECLARE @numPayDay AS numeric(2, 0)
    DECLARE @numPaySite AS numeric(1, 0)
    DECLARE @numShiharaiKubun AS numeric(1, 0)
    DECLARE @dateShiharaiKijitsu AS Date

    SELECT @numPayDay = [支払日]
          ,@numPaySite = [支払ｻｲﾄ]
          ,@numShiharaiKubun = [支払区分]
    FROM [M_企業仕入先]
    WHERE [企業CD] = @numKigyoCode AND [仕入先CD] = @numShiiresakiCode;

    IF @numPayDay = 99
    BEGIN
        SET @dateShiharaiKijitsu = EOMONTH(DATEADD(MONTH, @numPaySite, CONVERT(DATE, @varSeikyuGetsudo + '/01')));
    END
    ELSE
    BEGIN
        SET @dateShiharaiKijitsu = DATEADD(MONTH, @numPaySite, CONVERT(DATE, @varSeikyuGetsudo + '/' + RIGHT('00' + CAST(@numPayDay AS NVARCHAR), 2)));
    END

    IF @numShiharaiKubun = 1
    BEGIN
        WHILE DATEPART(WEEKDAY, @dateShiharaiKijitsu) IN (1,7) OR
              EXISTS (SELECT * FROM [M_祝祭日] WHERE [年月日] = @dateShiharaiKijitsu)
        BEGIN
            SET @dateShiharaiKijitsu = DATEADD(DAY, -1, @dateShiharaiKijitsu);
        END
    END
    ELSE IF @numShiharaiKubun = 2
    BEGIN
        WHILE DATEPART(WEEKDAY, @dateShiharaiKijitsu) IN (1,7) OR 
              EXISTS (SELECT * FROM [M_祝祭日] WHERE [年月日] = @dateShiharaiKijitsu)
        BEGIN
            SET @dateShiharaiKijitsu = DATEADD(DAY, 1, @dateShiharaiKijitsu);
        END
    END

    RETURN @dateShiharaiKijitsu
END

GO
