if exists (select * from dbo.sysobjects where id = object_id(N'[fn_ZTrim]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_ZTrim
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_ZTrim(
	 @strValue	NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_ZTrim
 *	機能概要	: 全角も対応したTrimを行う。
 *				: ただし、要素中に連続する半角空白があると全角空白に置換される（制限）
 *	引数		: strValue		: 入力文字列
 *	戻値		: Trim済文字列
 *	備考		: 
 *	更新履歴	: Rev 11.09.09 新規作成 by 吉村
 ************************************************************************/
BEGIN
	SET @strValue = COALESCE(@strValue, '')
	SET @strValue = REPLACE(@strValue COLLATE Japanese_BIN, '　', '  ')
	SET @strValue = RTRIM(LTRIM(@strValue))
	SET @strValue = REPLACE(@strValue COLLATE Japanese_BIN, '  ', '　')
	RETURN @strValue
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

