SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_ConvertToNendo
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_ConvertToNendo(
	 @strInputDate		varchar(10)
	,@intKessanTsuki	int
	,@intKessanbi		int
	,@intNendoFlg		int
	,@intGetsudoFlg		int
)
RETURNS varchar(4)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_ConvertToNendo
 *	機能概要	: 日付文字列から年度4桁文字列を返却する。
 *				: 日付10桁→対応する年度4桁
 *				: 月度7桁→対応する年度4桁
 *				: 年4桁→入力をそのまま返却
 *	引数		: strInputDate		: 入力日付文字列
 *				: intKessanTsuki	: 決算月(企業マスタ)
 *				: intKessanbi		: 決算日(企業マスタ)
 *				: intNendoFlg		: 年度フラグ(企業マスタ)
 *				: intGetsudoFlg		: 月度フラグ(企業マスタ)
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 11.07.22 新規作成 by 吉村
 ************************************************************************/
BEGIN
	-- Declare the return variable here
	DECLARE @strTmpDate			varchar(10)
	DECLARE @strResult			varchar(4)
	
	------------------------------------------------------
	-- 入力日付文字列長で場合分け
	------------------------------------------------------
	If LEN(@strInputDate) = 10
	BEGIN
		--日⇒年月⇒年度に変換
		SET @strTmpDate = dbo.fn_GetGetsudo(@strInputDate,@intKessanbi,@intGetsudoFlg)
		SET @strResult = CAST(dbo.fn_GetNendo(@strTmpDate,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg) AS VARCHAR(10))
	END
	Else If LEN(@strInputDate) >= 7
	BEGIN
		--年月⇒年度に変換
		SET @strTmpDate = LEFT(@strInputDate, 7)
		SET @strResult = CAST(dbo.fn_GetNendo(@strTmpDate,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg) AS VARCHAR(10))
	END
	Else If LEN(@strInputDate) >= 4
	BEGIN
		--年度
		SET @strResult = LEFT(@strInputDate, 4)
	END
	RETURN (@strResult)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

