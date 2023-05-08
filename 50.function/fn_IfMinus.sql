IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_IfMinus]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_IfMinus]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_IfMinus](
     @numValue numeric(14, 4)
    ,@numDefault numeric(14, 4)
)
RETURNS numeric(14, 4)
AS
/************************************************************************
 *  オブジェクト: fn_IfMinus
 *  機能概要    : @numValue < 0 の時、@numDefaultを返し、それ以外の場合@numValueを返す
 *  引数        : @numValue numeric    : 対象数値
 *              : @numDefault numeric  : @numValue < 0の場合に返す数値
 *  戻り値      : @numValue numeric
 *  備考        : 
 *  更新履歴    : Rev 23.4.13  V2A9-510 60時間残業対応データ算出のための計算式追加（s-1232） by 横尾
 ************************************************************************/
BEGIN
    
    RETURN CASE WHEN @numValue < 0 THEN @numDefault ELSE @numValue END
    
END

GO
