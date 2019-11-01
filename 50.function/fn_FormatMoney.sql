if exists (select * from dbo.sysobjects where id = object_id(N'[fn_FormatMoney]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_FormatMoney
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_FormatMoney (
	 @monValue			MONEY
)
RETURNS NVARCHAR(MAX)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_FormatMoney
 *	機能概要	: MONEY型をカンマ区切り文字列に変換する。小数点以下のゼロは取り除く。
 *	引数		: monValue		: 入力値
 *	戻値		: カンマ区切り文字列
 *	備考		: 
 *	更新履歴	: Rev 11.09.09 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @strTemp NVARCHAR(MAX)
	SET @strTemp = CONVERT(varchar, CONVERT(money,@monValue), 1)
	SET @strTemp = CASE WHEN RIGHT(@strTemp, 1) = '0' THEN SUBSTRING(@strTemp, 0, LEN(@strTemp)) ELSE @strTemp END
	RETURN CASE WHEN RIGHT(@strTemp, 2) = '.0' THEN SUBSTRING(@strTemp, 0, LEN(@strTemp) - 1) ELSE @strTemp END
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

