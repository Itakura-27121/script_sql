SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PB_時間帯
GO

CREATE  PROCEDURE PB_時間帯
	 @KigyoCd 			numeric(8,0)		/* 企業CD */
	,@vcrTaisyobi  		varchar(10) 		/* 対象日(yyyy/mm/dd) */
	,@TenpoCd  			numeric(4,0) 		/* 店舗ｺｰﾄﾞ */
	,@vcrSort		  	varchar(100) 		/* ソート順 例)',M_企業勤務ﾊﾟﾀｰﾝ.開始時間 desc'→前にカンマをつける*/
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PB_時間帯
//  版数		: 001
//  機能概要		: 勤怠基本マスタから単価時間を見つけるバージョン
//  引数		: 
//  戻り値		:
//  備考		: 単価関連マスタがリリースされる時用にパラメータをつけています
//  更新履歴　	: 2002/01/24 Rev1.0.0 by 林田
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 */
/*---------------*/
DECLARE @agstrQuery                  nvarchar(4000)	/* SQL文字列 */

/*-----------------------*/
/*	初期処理	 */
/*-----------------------*/

	SET  @agstrQuery ='

		SELECT 
			M_勤怠基本.単価1開始時間,
			1 as 順番,
			M_店舗.店舗CD,
			M_勤怠基本.企業CD
		FROM M_勤怠基本 INNER JOIN M_店舗 ON 
			M_勤怠基本.企業CD = M_店舗.企業CD
		WHERE M_勤怠基本.企業CD=' + CONVERT(varchar,@KigyoCd)

		IF Not(@TenpoCd=0)
			BEGIN
				SET @agstrQuery = @agstrQuery + ' AND 店舗CD=' + CONVERT(varchar,@TenpoCd)
			END

	SET  @agstrQuery = @agstrQuery + ' AND (単価1開始時間<>'''' AND 単価1開始時間 IS NOT NULL) 


	UNION
		SELECT 
			M_勤怠基本.単価2開始時間,
			2 as 順番,
			M_店舗.店舗CD,
			M_勤怠基本.企業CD
		FROM M_勤怠基本 INNER JOIN M_店舗 ON 
			M_勤怠基本.企業CD = M_店舗.企業CD
		WHERE M_勤怠基本.企業CD=' + CONVERT(varchar,@KigyoCd)

		IF Not(@TenpoCd=0)
			BEGIN
				SET @agstrQuery = @agstrQuery + ' AND 店舗CD=' + CONVERT(varchar,@TenpoCd)
			END

	SET  @agstrQuery = @agstrQuery + ' AND (単価2開始時間<>'''' AND 単価2開始時間 IS NOT NULL) 

	UNION
		SELECT 
			M_勤怠基本.単価3開始時間,
			3 as 順番,
			M_店舗.店舗CD,
			M_勤怠基本.企業CD
		FROM M_勤怠基本 INNER JOIN M_店舗 ON 
			M_勤怠基本.企業CD = M_店舗.企業CD
		WHERE M_勤怠基本.企業CD=' + CONVERT(varchar,@KigyoCd)

		IF Not(@TenpoCd=0)
			BEGIN
				SET @agstrQuery = @agstrQuery + ' AND 店舗CD=' + CONVERT(varchar,@TenpoCd)
			END

	SET  @agstrQuery = @agstrQuery + ' AND (単価3開始時間<>'''' AND 単価3開始時間 IS NOT NULL) 

	UNION
		SELECT 
			M_勤怠基本.単価4開始時間,
			4 as 順番,
			M_店舗.店舗CD,
			M_勤怠基本.企業CD
		FROM M_勤怠基本 INNER JOIN M_店舗 ON M_勤怠基本.企業CD = M_店舗.企業CD
		WHERE M_勤怠基本.企業CD=' + CONVERT(varchar,@KigyoCd)

		IF Not(@TenpoCd=0)
			BEGIN
				SET @agstrQuery = @agstrQuery + ' AND 店舗CD=' + CONVERT(varchar,@TenpoCd)
			END

	SET  @agstrQuery = @agstrQuery + ' AND (単価4開始時間<>'''' AND 単価4開始時間 IS NOT NULL) ORDER BY M_店舗.店舗CD,順番'


exec(@agstrQuery)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

