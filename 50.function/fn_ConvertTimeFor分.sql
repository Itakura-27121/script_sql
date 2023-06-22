IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[ConvertTimeFor分]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[ConvertTimeFor分]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[ConvertTimeFor分](
     @numTime AS numeric(19, 4)
)
RETURNS numeric(19, 4)
AS
/************************************************************************
 *  オブジェクト: [ConvertTimeFor分]
 *  機能概要    : 時間(Hour)のnumeric値を整数の分(Minute)と対応する値に変換する処理
 *  引数        : @numTime : 変換対象の時間
 *  戻り値      : 変換後の時間
 *  備考        : 勤怠用DBに登録する必要がある
 *              : 『×60して時間を分に直し、四捨五入して整数に丸めた後、÷60して再び小数第４位まで有効に丸める』
 *  更新履歴    : Rev 23.6.22  V2A9-753 残業時間算出の整合性向上の改修(s-1249) by 吉村
 ************************************************************************/
BEGIN
    RETURN ROUND(Round(@numTime * 60, 0) / 60, 4)
END

GO
