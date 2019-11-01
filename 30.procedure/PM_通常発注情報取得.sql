SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PM_通常発注情報取得
GO

CREATE  PROCEDURE PM_通常発注情報取得
	 @intKigyoCd 		int				/* 企業CD */
	 ,@intShiiresakiCd 	int				/* 仕入先CD */
	 ,@intWKKeyCd		int				/* 店舗CD */
	 ,@intKbnFlg 		int				/* 区分ﾌﾗｸﾞ */
/* add-sta 2005/07/12 by H.Abe */
	,@intHaisoPatternCd	int				/* 配送パターンCD */
/* add-end 2005/07/12 by H.Abe */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_通常発注情報取得
//  版数		: 001
//  機能概要	:
//  引数		: @intKigyoCd 		企業CD
//    		    : @intShiiresakiCd 	仕入先CD
//    		    : @intWKKeyCd 		店舗CDまたは地区CD
//			 　 : @intKbnFlg 		1:店舗　2:地区　3:企業　
//				  @varUserID 		ユーザーＩＤ
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/08/01	 Rev1.0.0 by 中本 新規追加
//              : 2005/07/12     Rev5.7.15 by 安倍 仕入先配送パターン追加対応
//              : 2007/06/12 Rev7.6.13 通常配送に全て配送設定無しの設定を可能とする by 安倍

//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

DECLARE @intNohin1 int
DECLARE @intNohin2 int
DECLARE @intNohin3 int
DECLARE @intNohin4 int
DECLARE @intNohin5 int
DECLARE @intNohin6 int
DECLARE @intNohin7 int
DECLARE @intTodayNohin1 int
DECLARE @intTodayNohin2 int
DECLARE @intTodayNohin3 int
DECLARE @intTodayNohin4 int
DECLARE @intTodayNohin5 int
DECLARE @intTodayNohin6 int
DECLARE @intTodayNohin7 int

DECLARE @intTikuCd int				/* 地区CD */

SET @intNohin1 = NULL
SET @intNohin2 = NULL
SET @intNohin3 = NULL
SET @intNohin4 = NULL
SET @intNohin5 = NULL
SET @intNohin6 = NULL
SET @intNohin7 = NULL
SET @intTodayNohin1 = NULL
SET @intTodayNohin2 = NULL
SET @intTodayNohin3 = NULL
SET @intTodayNohin4 = NULL
SET @intTodayNohin5 = NULL
SET @intTodayNohin6 = NULL
SET @intTodayNohin7 = NULL

/* 店舗の場合、M_配送基本地区を検索 */
IF @intKbnFlg = 1	
BEGIN
	/* 営業所CD取得 */
	SET @intTikuCd = NULL
	SELECT
		@intTikuCd = 営業所CD
	FROM
		M_仕入先営業所設定
	WHERE
		企業CD=@intKigyoCd
		AND 仕入先CD=@intShiiresakiCd
		AND 店舗CD=@intWKKeyCd

	/* 営業所が設定されている場合はM_配送基本地区を検索 */
	IF @intTikuCd IS NOT NULL
	BEGIN
		SELECT 
			@intNohin1 = SUM(CASE WHEN 当日納品区分=0 then 納品日1 ELSE 0 END)
			,@intNohin2 = SUM(CASE WHEN 当日納品区分=0 then 納品日2 ELSE 0 END)
			,@intNohin3 = SUM(CASE WHEN 当日納品区分=0 then 納品日3 ELSE 0 END)
			,@intNohin4 = SUM(CASE WHEN 当日納品区分=0 then 納品日4 ELSE 0 END)
			,@intNohin5 = SUM(CASE WHEN 当日納品区分=0 then 納品日5 ELSE 0 END)
			,@intNohin6 = SUM(CASE WHEN 当日納品区分=0 then 納品日6 ELSE 0 END)
			,@intNohin7 = SUM(CASE WHEN 当日納品区分=0 then 納品日7 ELSE 0 END)
			,@intTodayNohin1	= SUM(CASE WHEN 当日納品区分=1 then 納品日1 ELSE 0 END)
			,@intTodayNohin2	= SUM(CASE WHEN 当日納品区分=1 then 納品日2 ELSE 0 END)
			,@intTodayNohin3	= SUM(CASE WHEN 当日納品区分=1 then 納品日3 ELSE 0 END)
			,@intTodayNohin4	= SUM(CASE WHEN 当日納品区分=1 then 納品日4 ELSE 0 END)
			,@intTodayNohin5    = SUM(CASE WHEN 当日納品区分=1 then 納品日5 ELSE 0 END)
			,@intTodayNohin6	= SUM(CASE WHEN 当日納品区分=1 then 納品日6 ELSE 0 END)
			,@intTodayNohin7	= SUM(CASE WHEN 当日納品区分=1 then 納品日7 ELSE 0 END)
		FROM M_配送基本地区
		WHERE 企業CD=@intKigyoCd
		AND 仕入先CD=@intShiiresakiCd
		AND 地区CD=@intTikuCd
/* add-sta 2005/07/12 by H.Abe */
		AND 配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
		GROUP BY 企業CD,仕入先CD,地区CD
	END
END

/* 地区の場合、または店舗で通常納品が設定されていない場合、M_配送基本を検索 */
IF @intNohin1 IS NULL OR (@intNohin1=0 AND @intNohin2=0 AND @intNohin3=0 AND @intNohin4=0 AND @intNohin5=0 AND @intNohin6=0 AND @intNohin7=0) 
BEGIN
	SELECT 
		@intNohin1 = SUM(CASE WHEN 当日納品区分=0 then 納品日1 ELSE 0 END)
		,@intNohin2 = SUM(CASE WHEN 当日納品区分=0 then 納品日2 ELSE 0 END)
		,@intNohin3 = SUM(CASE WHEN 当日納品区分=0 then 納品日3 ELSE 0 END)
		,@intNohin4 = SUM(CASE WHEN 当日納品区分=0 then 納品日4 ELSE 0 END)
		,@intNohin5 = SUM(CASE WHEN 当日納品区分=0 then 納品日5 ELSE 0 END)
		,@intNohin6 = SUM(CASE WHEN 当日納品区分=0 then 納品日6 ELSE 0 END)
		,@intNohin7 = SUM(CASE WHEN 当日納品区分=0 then 納品日7 ELSE 0 END)
		,@intTodayNohin1	= SUM(CASE WHEN 当日納品区分=1 then 納品日1 ELSE 0 END)
		,@intTodayNohin2	= SUM(CASE WHEN 当日納品区分=1 then 納品日2 ELSE 0 END)
		,@intTodayNohin3	= SUM(CASE WHEN 当日納品区分=1 then 納品日3 ELSE 0 END)
		,@intTodayNohin4	= SUM(CASE WHEN 当日納品区分=1 then 納品日4 ELSE 0 END)
		,@intTodayNohin5    = SUM(CASE WHEN 当日納品区分=1 then 納品日5 ELSE 0 END)
		,@intTodayNohin6	= SUM(CASE WHEN 当日納品区分=1 then 納品日6 ELSE 0 END)
		,@intTodayNohin7	= SUM(CASE WHEN 当日納品区分=1 then 納品日7 ELSE 0 END)
	FROM 
	M_配送基本 
	WHERE M_配送基本.企業CD=@intKigyoCd
	AND M_配送基本.仕入先CD=@intShiiresakiCd
/* add-sta 2005/07/12 by H.Abe */
	AND M_配送基本.配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
	GROUP BY M_配送基本.企業CD,M_配送基本.仕入先CD
END

/* M_配送基本にも設定されていない場合、前日発注日をｾｯﾄ */
IF @intNohin1 IS NULL OR (
	(@intNohin1=0 AND @intNohin2=0 AND @intNohin3=0 AND @intNohin4=0 AND @intNohin5=0 AND @intNohin6=0 AND @intNohin7=0) And 
	(@intTodayNohin1=0 and @intTodayNohin2=0 and @intTodayNohin3=0 and @intTodayNohin4=0 and @intTodayNohin5=0 and @intTodayNohin6=0 and @intTodayNohin7=0))
BEGIN
	SET @intNohin1 = 7
	SET @intNohin2 = 1
	SET @intNohin3 = 2
	SET @intNohin4 = 3
	SET @intNohin5 = 4
	SET @intNohin6 = 5
	SET @intNohin7 = 6
	SET @intTodayNohin1 = 0
	SET @intTodayNohin2 = 0
	SET @intTodayNohin3 = 0
	SET @intTodayNohin4 = 0
	SET @intTodayNohin5 = 0
	SET @intTodayNohin6 = 0
	SET @intTodayNohin7 = 0
END

SELECT @intNohin1,@intNohin2,@intNohin3,@intNohin4,@intNohin5,@intNohin6,@intNohin7,@intTodayNohin1,@intTodayNohin2,@intTodayNohin3,@intTodayNohin4,@intTodayNohin5,@intTodayNohin6,@intTodayNohin7

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
