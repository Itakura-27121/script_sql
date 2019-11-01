if exists (select * from dbo.sysobjects where id = object_id(N'[fn_Trim]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_Trim
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_Trim(
	 @strValue	NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_Trim
 *	機能概要	: RTRIM(LTRIM(入力文字列))を行う。
 *	引数		: strValue		: 入力文字列
 *	戻値		: Trim済文字列
 *	備考		: 
 *	更新履歴	: Rev 11.09.09 新規作成 by 吉村
 ************************************************************************/
BEGIN
	SET @strValue = COALESCE(@strValue, '')
	SET @strValue = RTRIM(LTRIM(@strValue))
	RETURN @strValue
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

