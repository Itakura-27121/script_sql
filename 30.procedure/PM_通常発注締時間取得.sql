SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PM_通常発注締時間取得
GO

CREATE  PROCEDURE PM_通常発注締時間取得
	 @intKigyoCd 		int				/* 企業CD */
	 ,@intShiiresakiCd 	int				/* 仕入先CD */
	 ,@intTenpoCd		int				/* 店舗CD */
	 ,@intTikuCd		int				/* 店舗CD */
	 ,@intKbnFlg 		int				/* 区分ﾌﾗｸﾞ */
/* add-sta 2005/07/12 by H.Abe */
	,@intHaisoPatternCd	int				/* 配送パターンCD */
/* add-end 2005/07/12 by H.Abe */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_通常発注締時間取得
//  版数		: 001
//  機能概要	:
//  引数		: @intKigyoCd 		企業CD
//    		    : @intShiiresakiCd 	仕入先CD
//    		    : @intTenpoCd 		店舗CDまたは地区CD
//			 　 : @intKbnFlg 		1:店舗　2:地区　3:企業　
//				  @varUserID 		ユーザーＩＤ
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/08/01	 Rev1.0.0 by 中本 新規追加
//  更新履歴　	: 2003/12/05	 Rev 3.12.5 by 山村 初期値の変更
//  更新履歴　	: 2005/07/12	 Rev5.7.15 by 安倍 仕入先配送パターン追加対応
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

DECLARE @intNohin1 varchar(5)
DECLARE @intNohin2 varchar(5)
DECLARE @intNohin3 varchar(5)
DECLARE @intNohin4 varchar(5)
DECLARE @intNohin5 varchar(5)
DECLARE @intNohin6 varchar(5)
DECLARE @intNohin7 varchar(5)
DECLARE @intTodayNohin1 varchar(5)
DECLARE @intTodayNohin2 varchar(5)
DECLARE @intTodayNohin3 varchar(5)
DECLARE @intTodayNohin4 varchar(5)
DECLARE @intTodayNohin5 varchar(5)
DECLARE @intTodayNohin6 varchar(5)
DECLARE @intTodayNohin7 varchar(5)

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

/* 店舗の場合 */
IF @intKbnFlg = 1	
BEGIN
	IF @intTikuCd <> 0
	BEGIN
		SELECT 
			@intNohin1 =MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
			,@intNohin2 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
			,@intNohin3 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
			,@intNohin4 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
			,@intNohin5 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
			,@intNohin6 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
			,@intNohin7 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin1 =MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin2 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin3 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin4 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin5 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin6 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
			,@intTodayNohin7 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
		FROM 
			M_発注締時間 
		WHERE 
			M_発注締時間.仕入先CD = @intShiiresakiCd  
			AND M_発注締時間.店舗CD=0
			AND M_発注締時間.企業CD=@intKigyoCd
			AND M_発注締時間.発注日='9999/99/99' 
			AND M_発注締時間.営業所CD=@intTikuCd
/* add-sta 2005/07/12 by H.Abe */
			AND M_発注締時間.配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
		GROUP BY 
			M_発注締時間.企業CD,M_発注締時間.店舗CD,M_発注締時間.仕入先CD	
/* add-sta 2005/07/12 by H.Abe */
			, M_発注締時間.配送パターンCD
/* add-end 2005/07/12 by H.Abe */
	END
END

/* 地区の場合、または店舗で通常納品が設定されていない場合、企業の発注締時間情報を検索 */
IF @intNohin1 IS NULL 
BEGIN
	SELECT 
		@intNohin1 =MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
		,@intNohin2 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
		,@intNohin3 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
		,@intNohin4 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
		,@intNohin5 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
		,@intNohin6 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
		,@intNohin7 = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin1 =MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin2 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin3 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin4 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin5 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin6 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
		,@intTodayNohin7 = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
	FROM 
		M_発注締時間 
	WHERE 
		M_発注締時間.仕入先CD = @intShiiresakiCd  
		AND M_発注締時間.店舗CD=0
		AND M_発注締時間.企業CD=@intKigyoCd
		AND M_発注締時間.発注日='9999/99/99' 
		AND M_発注締時間.営業所CD=0
/* add-sta 2005/07/12 by H.Abe */
		AND M_発注締時間.配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
	GROUP BY 
		M_発注締時間.企業CD,M_発注締時間.仕入先CD	
/* add-sta 2005/07/12 by H.Abe */
		, M_発注締時間.配送パターンCD
/* add-end 2005/07/12 by H.Abe */
END

/* 企業の発注締時間情報も設定されていない場合 */
IF @intNohin1 IS NULL 
BEGIN
	SET @intNohin1 = ''
	SET @intNohin2 = ''
	SET @intNohin3 = ''
	SET @intNohin4 = ''
	SET @intNohin5 = ''
	SET @intNohin6 = ''
	SET @intNohin7 = ''
	SET @intTodayNohin1 = ''
	SET @intTodayNohin2 = ''
	SET @intTodayNohin3 = ''
	SET @intTodayNohin4 = ''
	SET @intTodayNohin5 = ''
	SET @intTodayNohin6 = ''
	SET @intTodayNohin7 = ''
END

SELECT @intNohin1,@intNohin2,@intNohin3,@intNohin4,@intNohin5,@intNohin6,@intNohin7,@intTodayNohin1,@intTodayNohin2,@intTodayNohin3,@intTodayNohin4,@intTodayNohin5,@intTodayNohin6,@intTodayNohin7

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
