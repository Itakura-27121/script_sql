if exists (select * from dbo.sysobjects where id = object_id(N'[fn_IfMinus]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_IfMinus
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_IfMinus(
     @numValue numeric
	 ,@numDefault numeric
)
RETURNS numeric

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_IfMinus
//  機能概要: @numValue < 0 の時、@numDefaultを返し、それ以外の場合@numValueを返す
//  引数　　: @numValue numeric    : 対象数値
// 　　 　　: @numDefault numeric  : @numValue < 0の場合に返す数値
//  戻り値　: @numValue numeric
//  備考　　:
//  更新履歴:  Rev 18.4.13  V2A9-510 60時間残業対応データ算出のための計算式追加（s-1232） by 横尾
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN

    IF @numValue < 0
            SET @numValue = @numDefault
          
    RETURN @numValue

END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

