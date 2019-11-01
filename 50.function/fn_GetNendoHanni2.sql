SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_GetNendoHanni2
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_GetNendoHanni2(
	 @strYear			varchar(4)
	,@intKessanTsuki	int
	,@intKessanbi		int
	,@intNendoFlg		int
	,@intGetsudoFlg		int
)
RETURNS varchar(20)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_GetNendoHanni2
 *	機能概要	: 年から、年度開始日+年度終了日文字列を返却する。
 *	引数		: strYear			: 入力年
 *				: intKessanTsuki	: 決算月(企業マスタ)
 *				: intKessanbi		: 決算日(企業マスタ)
 *				: intNendoFlg		: 年度フラグ(企業マスタ)
 *				: intGetsudoFlg		: 月度フラグ(企業マスタ)4
 *	戻値		: 年度開始日+年度終了日20桁文字列
 *	備考		: 
 *	更新履歴	: Rev 11.07.22 新規作成 by 吉村
 ************************************************************************/
BEGIN
	-- Declare the return variable here
	DECLARE @strTmpY			varchar(4)
	DECLARE @strTmpM			varchar(2)
	DECLARE @strTmpD			varchar(2)
	DECLARE @strTmpDate			varchar(10)
	DECLARE @strResult			varchar(20)
	
	------------------------------------------------------
	-- 入力日付文字列長で場合分け
	------------------------------------------------------
	--年度開始日
	IF @intKessanTsuki = 12 AND @intKessanbi = 99
		SET @strTmpY = @strYear
	ELSE
		SET @strTmpY = CAST(CAST(@strYear AS int) - @intNendoFlg AS varchar(4))
	
	IF @intKessanbi = 99
	BEGIN
		SET @strTmpDate = LEFT(REPLACE(CONVERT(varchar(10),DateAdd(m,1,CAST(@strTmpY + '/' + CAST(@intKessanTsuki AS varchar(2)) + '/01' AS DATETIME)),120),'-','/'), 10)
		SET @strTmpM = SUBSTRING(@strTmpDate, 6, 2)
		SET @strTmpD = RIGHT(@strTmpDate, 2)
	END
	ELSE
	BEGIN
		SET @strTmpM = CAST(DatePart(m, DateAdd(m,1,DateAdd(m,-1 * @intGetsudoFlg, CAST(@strTmpY + '/' + CAST(@intKessanTsuki AS varchar(2)) + '/01' AS DATETIME)))) AS varchar(2))
		SET @strTmpD = CAST(DatePart(d, DateAdd(d,1,CAST(@strTmpY + '/' + @strTmpM + '/' + CAST(@intKessanbi AS varchar(2)) AS DATETIME))) AS varchar(2))
	END
	SET @strTmpDate = LEFT(REPLACE(CONVERT(varchar(10),CAST(@strTmpY + '/' + @strTmpM + '/' + @strTmpD AS DATETIME),120),'-','/'), 10)
	
	SET @strResult = @strTmpDate + LEFT(REPLACE(CONVERT(varchar(10),DateAdd(d,-1,DateAdd(yy,1,CAST(@strTmpDate AS DATETIME))),120),'-','/'), 10)
	
	RETURN (@strResult)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

