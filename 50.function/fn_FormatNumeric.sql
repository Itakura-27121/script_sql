if exists (select * from dbo.sysobjects where id = object_id(N'[fn_FormatNumeric]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_FormatNumeric
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_FormatNumeric (
	 @numValue			NUMERIC(19,9)
)
RETURNS NVARCHAR(MAX)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_FormatNumeric
 *	機能概要	: NUMERIC型を文字列に変換する。小数点以下のゼロは取り除く。
 *	引数		: numValue		: 入力値
 *	戻値		: 数値文字列
 *	備考		: カンマ区切りにはならない
 *	更新履歴	: Rev 14.3.18 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @strTemp NVARCHAR(MAX)
	SET @strTemp = CONVERT(varchar, @numValue)
	WHILE (LEN(@strTemp) > 0)
	BEGIN
		IF RIGHT(@strTemp, 1) = '0'
			SET @strTemp = SUBSTRING(@strTemp, 1, LEN(@strTemp) - 1)
		ELSE
			BREAK
	END
	RETURN CASE WHEN RIGHT(@strTemp, 1) = '.' THEN SUBSTRING(@strTemp, 1, LEN(@strTemp) - 1) ELSE @strTemp END
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

