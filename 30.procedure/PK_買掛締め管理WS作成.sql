if exists (select * from sysobjects where id = object_id('PK_買掛締管理WS作成') and sysstat & 0xf = 4)
	drop procedure PK_買掛締管理WS作成
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PK_買掛締管理WS作成
//  版数	: 001
//  機能概要	: WS_買掛締管理作成
//  引数	: 
//  戻り値	:
//  備考	:
//  更新履歴　	: 2001/04/12 Ver 001 by 中本
//              : 2009/03/05 Rev 9.3.5 @agstrQuery/@vcrWhereのバイト数varchar(6000) by M.Iiduka
//              : 2010/05/13 Rev 10.5.13 @agstrQuery/@vcrWhereのバイト数varchar(7000) by M.Iiduka
//  　		: 2010/08/18 Rev. 10.8.18 締区分(0:本締、1:仮締)対応 山村
//  　		: Rev 14.7.2 @agstrQuery/@vcrWhereのバイト数varchar(8000)に変更　by 土井
//  　		: Rev 16.8.22 @agstrQuery/@vcrWhereのバイト数varchar(max)に変更　by 土井
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE PROCEDURE PK_買掛締管理WS作成
	@ShimeKbn numeric(1,0)	 			/* 締区分 */
	,@SyoriKbn numeric(1,0)	 			/* 処理区分 */
	,@KigyoCd int 					/* 企業CD */
	,@ShiiresakiData varchar(2200)			/* 仕入先CD(8), 締日(2), 請求単位計算フラグ(1) */
	,@ShimeYm varchar(7)				/* 締年月 */
	,@ShimeDay varchar(56)				/* 締日 */				

AS
SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/

DECLARE @agstrQuery 		varchar(max)	/* SQL文 */
DECLARE @intIdx 			int				/* ループカウンタ */
DECLARE @intStart 			int				/* 開始文字位置 */
DECLARE @vcrWhere 			varchar(max)	/* Where句 */
DECLARE @numShiiresakiCd 	numeric(8,0)    /* 仕入先CD */
DECLARE @vcrShimeDay 		varchar(10)     /* 締日 */
DECLARE @intShimeDayCnt 	int     		/* 締日件数 */
DECLARE @intShiiresakiCnt 	int     		/* 仕入先件数 */
DECLARE @strTblName			varchar(30) 	/* 更新対象テーブル名 */
DECLARE @numCurrentShorikai numeric(8,0)    /* 処理回 */

/*------------------------------------------------------------------------*/
/*       						処理 　　								　*/
/*------------------------------------------------------------------------*/

IF @ShimeKbn = 0
	BEGIN
		SET @strTblName = 'WS_買掛締め管理'
		/* 現在の処理回を取得 */
		SELECT 
			@numCurrentShorikai = Max(WS_買掛締め管理.処理回)
		FROM 
			WS_買掛締め管理
	END
ELSE
	BEGIN
		SET @strTblName = 'WS_買掛仮締め管理'
		/* 現在の処理回を取得 */
		SELECT 
			@numCurrentShorikai = Max(WS_買掛仮締め管理.処理回)
		FROM 
			WS_買掛仮締め管理
	END


/* エラー時 */
IF @@error <> 0 
BEGIN
	RETURN 100
END

/* 最新処理回を求める */
IF @numCurrentShorikai IS NULL  
	SET @numCurrentShorikai = 1
ELSE
	SET @numCurrentShorikai = @numCurrentShorikai + 1

/* 指定された締年月日のデータを削除　*/
SET @agstrQuery = 'DELETE FROM ' + @strTblName +
				  ' WHERE ((企業CD=' + CONVERT(varchar,@KigyoCd) + ') AND '

/* Where句作成	*/
SET @intIdx = 1
SET @intStart = 1
SET @vcrWhere = NULL

SET @numShiiresakiCd = CONVERT(numeric,SUBSTRING(@ShiiresakiData,@intStart,8))			/* 仕入先コード取得 */
SET @vcrShimeDay = @ShimeYm + '/' + SUBSTRING(@ShiiresakiData,@intStart + 8,2)			/* 締日取得 */
SET @vcrWhere = '(仕入先CD = ' + CONVERT(varchar,@numShiiresakiCd) + ' AND '
SET @vcrWhere = @vcrWhere + '締年月日 = ' + '''' + @vcrShimeDay + '''' + ')'
SET @intIdx = @intIdx + 1
SET @intStart =  @intStart + 11

SET @intShiiresakiCnt = CONVERT(int,LEN(@ShiiresakiData)/11)						/* 仕入先件数取得 */

WHILE @intIdx <= @intShiiresakiCnt
BEGIN
	SET @numShiiresakiCd = CONVERT(numeric,SUBSTRING(@ShiiresakiData,@intStart,8))		/* 仕入先コード取得 */
	SET @vcrShimeDay = @ShimeYm + '/' + SUBSTRING(@ShiiresakiData,@intStart + 8,2)		/* 締日取得 */
	SET @vcrWhere = @vcrWhere + ' OR (仕入先CD = ' + CONVERT(varchar,@numShiiresakiCd) + ' AND '
	SET @vcrWhere = @vcrWhere + '締年月日 = ' + '''' + @vcrShimeDay + '''' + ')'
	SET @intIdx = @intIdx + 1
	SET @intStart =  @intStart + 11
END

SET @agstrQuery = @agstrQuery +  '(' + @vcrWhere + '))'

EXEC(@agstrQuery)

/* エラー時 */
IF @@error <> 0 
BEGIN
	RETURN 100
END

/* 指定された締年月日のデータを登録　*/
SET @intIdx = 1
SET @intStart = 1
SET @vcrWhere = NULL

WHILE @intIdx <= @intShiiresakiCnt
BEGIN

	SET @numShiiresakiCd = CONVERT(numeric,SUBSTRING(@ShiiresakiData,@intStart,8))			/* 仕入先コード取得 */
	SET @vcrShimeDay = @ShimeYm + '/' + SUBSTRING(@ShiiresakiData,@intStart + 8,2)			/* 締日取得 */

	SET @agstrQuery = 'INSERT INTO ' + @strTblName + ' (' +
					  '企業CD,仕入先CD,締年月日,処理回,処理ｽﾃｰﾀｽ,処理区分' + 
					  ')VALUES(' +
					  CONVERT(varchar,@KigyoCd) + ',' + 
					  CONVERT(varchar,@numShiiresakiCd) + ',' + 
					  '''' + @vcrShimeDay + '''' + ',' + 
					  CONVERT(varchar,@numCurrentShorikai) + ',0,' + CONVERT(varchar,@SyoriKbn) + ')'
	EXEC(@agstrQuery)

	/* エラー時 */
	IF @@error <> 0 
	BEGIN
		RETURN 100
	END

	SET	@intIdx = @intIdx + 1
	SET @intStart = @intStart + 11
END

