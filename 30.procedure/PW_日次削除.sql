SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_日次削除
GO

CREATE  PROCEDURE PW_日次削除
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_日次削除
■	版数			:	002
■	機能概要	:	各ワークファイルを削除
■	引数			:	@wkDate		作業日付(YYYYMMDD) 省略時はシステム日付を使用
■						:	@SysDate	作業時刻(HH24MISS) 省略時はシステム時刻を使用
■	戻り値		:
■	備考			:
■	更新履歴	: 2001/04/12 	新規作成 by 山口
■	更新履歴	: 2001/05/21 	入出荷予定伝票MF削除・入出荷予定伝票HF削除の条件に
■						「出荷確定ﾌﾗｸﾞ<>0 OR 検品ﾌﾗｸﾞ<>0」を追加 	by 田中
■	更新履歴	: 2001/10/09 	入出荷予定伝票MF削除・入出荷予定伝票HF削除の条件に
■						「出荷確定ﾌﾗｸﾞ<>0 AND 検品ﾌﾗｸﾞ<>0」に変更 by 山口
■	更新履歴	: 2010/02/14 	H_発注F,H_ﾒﾆｭｰ予測F,H_ﾒﾆｭｰ予測訂正Fを削除対象から外す。 by yamamura
■	更新履歴	: 2021/04/05 	【保守対応】入出荷予定伝票ｻﾌﾞHF、ｻﾌﾞMF削除追加(help-6534) by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--コントロールＭからの取得
DECLARE @numHatyu	numeric(3,0)			--発注Ｆ保存日数
DECLARE @numMenu	numeric(3,0)			--メニュー保存日数
DECLARE @numNyuka	numeric(3,0)			--入荷予定保存日数

DECLARE @agstrQuery		varchar(1000)	--SQL文字列
DECLARE @varDelTime		varchar(10)			--削除対象時刻


/*------------------*/
/*       処理      	     */
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */
	-- M_ｺﾝﾄﾛｰﾙ取得
	SELECT @numHatyu = 発注F保存日数,	@numMenu = ﾒﾆｭｰ予測F保存日数,	@numNyuka = 入出荷予定F保存日数
			FROM M_ｺﾝﾄﾛｰﾙ WHERE ID = 1

	-- 発注F削除
/*
	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(DAY,@numHatyu*(-1),GETDATE()),120),'-','/'),10)
	SET @agstrQuery ='DELETE FROM H_発注F WHERE 納品日 < ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ﾒﾆｭｰ予測F削除
	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(DAY,@numMenu*(-1),GETDATE()),120),'-','/'),10)
	SET @agstrQuery ='DELETE FROM H_ﾒﾆｭｰ予測F WHERE 納品日 < ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ﾒﾆｭｰ予測計算F削除
	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(DAY,@numMenu*(-1),GETDATE()),120),'-','/'),10)
	SET @agstrQuery ='DELETE FROM H_ﾒﾆｭｰ予測計算F WHERE 納品日 < ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ﾒﾆｭｰ予測訂正F削除
	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(DAY,@numMenu*(-1),GETDATE()),120),'-','/'),10)
	SET @agstrQuery ='DELETE FROM H_ﾒﾆｭｰ予測訂正F WHERE 納品日 < ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack
*/
	-- 入出荷予定伝票MF削除
	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(DAY,@numNyuka*(-1),GETDATE()),120),'-','/'),10)

	SET @agstrQuery = 'DELETE FROM S_入出荷予定伝票ｻﾌﾞMF '
	SET @agstrQuery = @agstrQuery + ' WHERE EXISTS ( '
	SET @agstrQuery = @agstrQuery + ' SELECT * FROM S_入出荷予定伝票HF '
	SET @agstrQuery = @agstrQuery + ' WHERE S_入出荷予定伝票HF.仕入日 < ''' + @varDelTime + ''' '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.出荷確定ﾌﾗｸﾞ<>0 AND S_入出荷予定伝票HF.検品ﾌﾗｸﾞ<>0 '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票ｻﾌﾞMF.企業CD '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票ｻﾌﾞMF.企業伝票番号 '
	SET @agstrQuery = @agstrQuery + ')'
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	SET @agstrQuery = 'DELETE FROM S_入出荷予定伝票ｻﾌﾞHF '
	SET @agstrQuery = @agstrQuery + ' WHERE EXISTS ( '
	SET @agstrQuery = @agstrQuery + ' SELECT * FROM S_入出荷予定伝票HF '
	SET @agstrQuery = @agstrQuery + ' WHERE S_入出荷予定伝票HF.仕入日 < ''' + @varDelTime + ''' '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.出荷確定ﾌﾗｸﾞ<>0 AND S_入出荷予定伝票HF.検品ﾌﾗｸﾞ<>0 '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票ｻﾌﾞHF.企業CD '
	SET @agstrQuery = @agstrQuery + ' AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票ｻﾌﾞHF.企業伝票番号 '
	SET @agstrQuery = @agstrQuery + ')'
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	SET @agstrQuery = 'DELETE S_入出荷予定伝票MF '
	SET @agstrQuery = @agstrQuery + 'FROM S_入出荷予定伝票HF INNER JOIN S_入出荷予定伝票MF ON '
	SET @agstrQuery = @agstrQuery + 'S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号 '
	SET @agstrQuery = @agstrQuery + 'AND S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票MF.企業CD '
	SET @agstrQuery = @agstrQuery + 'WHERE S_入出荷予定伝票HF.仕入日 < ''' + @varDelTime + ''' '
	SET @agstrQuery = @agstrQuery + 'AND S_入出荷予定伝票HF.出荷確定ﾌﾗｸﾞ<>0 AND S_入出荷予定伝票HF.検品ﾌﾗｸﾞ<>0'
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- 入出荷予定伝票HF削除
	SET @agstrQuery = 'DELETE S_入出荷予定伝票HF WHERE 仕入日 < ''' + @varDelTime + ''' '
	SET @agstrQuery = @agstrQuery + 'AND 出荷確定ﾌﾗｸﾞ<>0 AND 検品ﾌﾗｸﾞ<>0'
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

