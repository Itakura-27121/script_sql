SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_自動検品
GO

CREATE PROCEDURE PS_自動検品
	@numCnt		int		output	/* 処理件数(戻り値) */

AS
/************************************************************************
 *  オブジェクト: [PS_自動検品]
 *  機能概要    : S_仕入伝票(HF,MF)の作成,S_入出荷予定伝票HF更新,G_在庫F更新
 *  引数        : @numCnt   : 処理件数(戻り値)
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 
 *  更新履歴    : 2001/02/21 Ver 001 by 山村
 *              : 2001/03/23 Ver 002 by 山村 検品対象の追加(出荷修正ﾌﾗｸﾞ=1)
 *              : 2002/02/26 Ver 2.0.0 by 山村 在庫更新に伴う変更
 *              : 2002/04/11 Ver 2.1.0 by 中本 在庫更新に伴う変更
 *              : 2002/07/09 Ver 2.1.1 by 山村 締日入力対応,在庫ｺﾝﾄﾛｰﾙがない場合は在庫は作成しないように修正
 *              : Rev 4.3.5    検品条件に検品区分=2追加 by 山村
 *              : Rev 4.5.10   仕入伝票に営業所CDも設定するように修正 by 山村
 *              : Rev 5.1.24   対象伝票取得部をVB化(検品区分追加による修正)  by 山村
 *              : Rev 7.5.29   翌月棚卸出庫数の計算のバグ修正 (+ → -) by 山村
 *              : Rev 7.6.29   発注入力摘要文言追加対応 by 飯塚
 *              : Rev 13.5.27  経費科目在庫計上区分および単価計算区分2対応 G_在庫FINSERT時のバグ修正 by 酒匂
 *              : Rev 13.9.22  INS時当月の最終仕入がセットされないバグ修正 G_在庫FINSERT時のバグ修正 by ya
 *              : Rev 14.2.18  S_仕入伝票ｻﾌﾞHFの登録処理を追加 by 佐藤
 *              : Rev 15.10.28 No.15_062 棚卸評価単価の計上仕様改善 G_在庫Fの更新方法修正 by 吉村
 *              : Rev 16.5.27  No.16_007 ホンダ開発 [S_仕入伝票ｻﾌﾞMF]の登録を追加 by 吉村
 *              : Rev 18.6.15  No.18_029  【ウオクニ様対応含む】使用日対応(s-856)対応 by 石川
 *              : Rev 19.5.14  No.18_015 軽減税率対応(s-57) by 藤本
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE	@ExecuteNo		int				/* 実行ｺｰﾄﾞ */
DECLARE @R_value		int				/* 戻り値 */
DECLARE @UserID			varchar(8)		/* ﾕｰｻﾞID */

DECLARE @vcrSyokuzaiCd	varchar(13)     /* 企業食材CD */
DECLARE @vcrKigyo		numeric(8,0)    /* 企業CD */
DECLARE @vcrTenpo		numeric(4,0)    /* 店舗CD */
DECLARE @vcrBumon		numeric(4,0)   	/* 部門CD */
DECLARE @vcrSu			money    		/* 数量 */
DECLARE @vcrTenpoKin	numeric(9,0)    /* 店舗金額 */
DECLARE @vcrTenpoTan	money    		/* 店舗金額 */
DECLARE @vcrHonbuKin	numeric(9,0)   	/* 本部金額 */
DECLARE @vcrHonbuTan	money   		/* 本部金額 */
DECLARE @vcrDate		varchar(10)    	/* 精算仕入日 */
DECLARE @vcrKbn			int		    	/* 伝票区分 */
DECLARE @vcrDateShime	varchar(7)     	/* 在庫締日 */
DECLARE @vcrDateTana	varchar(10)    	/* 棚卸日 */
DECLARE @chkKigyo       numeric(8,0)    /* Check用企業CD */
DECLARE @intKessan		int 			/* 決算日 */
DECLARE @intGetudoFlg	int 			/* 月度ﾌﾗｸﾞ */
DECLARE @vcrKeihiKeijoKbn	int		   	/* 経費科目在庫計上区分(0:計上しない、1:計上する)	Rev13.5.27 */
DECLARE @vcrKeihiKbn		int	    	/* 経費区分			   (0:仕入、	  1:経費)  		Rev13.5.27 */
DECLARE @vcrTankaKbnS		int	    	/* 単価計算区分2	   (0:部門単位、  1:店舗単位) 	Rev13.5.27 */

DECLARE @intZaikoFlg	int						/* 在庫ﾌﾗｸﾞ */
DECLARE @intWork_Z		int						/* 在庫ワーク変数 */
DECLARE @vcrDateTana_Saishin	varchar(10)    	/* 最新棚卸日 */
DECLARE @vcrGetsudo_From		varchar(10)     /* 月度範囲(From) */
DECLARE @vcrGetsudo_To 			varchar(10)     /* 月度範囲(TO) */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */

DECLARE @vcrDenpyoNo	numeric(8,0)			/* 伝票番号 */
DECLARE @vcrKigyo_Den		numeric(8,0)		/* 企業CD */
DECLARE @ShimeNengetsu 			varchar(7)		/* 締年月 */

/* 在庫調整(追加)用変数 */
DECLARE @vcrDate_Prev	varchar(10)					/* 精算仕入日(更新前) */
DECLARE @TsukiKbn_Prev	int							/* 月区分(更新前) (0:当月,1:翌月) */

DECLARE @intUpdateTypeOfLastShiire	int				/* 最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
DECLARE @vcrGetsudoNext_From		varchar(10)     /* 翌月度範囲(From) */
DECLARE @vcrGetsudoNext_To 			varchar(10)     /* 翌月度範囲(TO) */
DECLARE @vcrTouLastShiireDate		varchar(10)		/* 当月末最終仕入日 */
DECLARE @vcrTouLastHonbuTanka		money			/* 当月末本部最終仕入単価 */
DECLARE @vcrTouLastTenpoTanka		money			/* 当月末最終仕入単価 */
DECLARE @vcrYokuLastShiireDate		varchar(10)		/* 翌月末最終仕入日 */
DECLARE @vcrYokuLastHonbuTanka		money			/* 翌月末本部最終仕入単価 */
DECLARE @vcrYokuLastTenpoTanka		money			/* 翌月末最終仕入単価 */

/*------------------*/
/*	 	処理		*/
/*------------------*/
	SET @numCnt = 0 /* 処理件数初期化 */
	
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	SET @UserID = 'GSP120' /* 固定 */
	
	/* 処理対象伝票 */
	DECLARE csrKoushinDenpyo CURSOR FOR 
	SELECT 企業CD,企業伝票番号 FROM WS_自動検品対象
	
	/* カーソルのオープン */
	OPEN csrKoushinDenpyo
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrKoushinDenpyo 
		  INTO @vcrKigyo_Den,
			   @vcrDenpyoNo
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			SET @vcrDate_Prev = ''
			
			BEGIN TRANSACTION	/* トランザクション */
			
			/* M_企業より決算日を取得 */
			SELECT
				 @intKessan = 決算日
				,@intGetudoFlg = 月度ﾌﾗｸﾞ
			FROM
				M_企業
			WHERE
				企業CD = @vcrKigyo_Den
			
			/* 在庫締年月を取得 */
			SET @chkKigyo = NULL
			SELECT
				 @chkKigyo = 企業CD
				,@ShimeNengetsu = 締年月
				,@vcrKeihiKeijoKbn = 経費科目在庫計上区分
				,@vcrTankaKbnS = 単価計算区分2
			FROM
				M_在庫ｺﾝﾄﾛｰﾙ
			WHERE
				企業CD = @vcrKigyo_Den
			
			/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(削除)を行う */
			IF NOT @chkKigyo IS NULL
			BEGIN
				/* 在庫調整(削除) */
				DECLARE csrKoushinSyokuzai CURSOR FOR 
				SELECT 
					 S_仕入伝票HF.企業CD
					,S_仕入伝票HF.店舗CD
					,S_仕入伝票HF.部門CD
					,S_仕入伝票MF.企業食材CD
					,SUM(S_仕入伝票MF.仕入数量) AS 数量
					,SUM(S_仕入伝票MF.店舗仕入金額) AS 店舗仕入金額
					,SUM(S_仕入伝票MF.仕入金額) AS 本部仕入金額
					,S_仕入伝票HF.精算仕入日
					,S_仕入伝票HF.伝票区分
					,M_科目.経費区分
				FROM
					S_仕入伝票MF 
				INNER JOIN S_仕入伝票HF ON 
					S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD 
				AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
				LEFT JOIN
					M_科目
				ON
					S_仕入伝票HF.企業CD=M_科目.企業CD 
				AND S_仕入伝票HF.科目CD=M_科目.科目CD
				WHERE
					S_仕入伝票HF.企業CD = @vcrKigyo_Den
				AND S_仕入伝票HF.企業伝票番号 = @vcrDenpyoNo
				GROUP BY 
					 S_仕入伝票HF.企業CD
					,S_仕入伝票HF.店舗CD
					,S_仕入伝票HF.部門CD
					,S_仕入伝票MF.企業食材CD
					,S_仕入伝票HF.精算仕入日
					,S_仕入伝票HF.伝票区分
					,M_科目.経費区分
				ORDER BY 
					 S_仕入伝票HF.企業CD
					,S_仕入伝票HF.店舗CD
					,S_仕入伝票HF.部門CD
					,S_仕入伝票HF.精算仕入日
					,S_仕入伝票MF.企業食材CD
				
				/* カーソルのオープン */
				OPEN csrKoushinSyokuzai
				
				/* レコードデータの読込み */
				FETCH NEXT FROM csrKoushinSyokuzai 
					  INTO @vcrKigyo,
						   @vcrTenpo,
						   @vcrBumon,
						   @vcrSyokuzaiCd,
						   @vcrSu,
						   @vcrTenpoKin,
						   @vcrHonbuKin,
						   @vcrDate,
						   @vcrKbn,
						   @vcrKeihiKbn
				
				/* 対象食材がある場合のみ処理 */
				IF @@FETCH_STATUS <> -1 
				BEGIN
					/* 精算仕入日(在庫調整(削除)時)の保持 */
					SET @vcrDate_Prev = @vcrDate
					
					/* 取得件数分繰り返す */
					WHILE @@FETCH_STATUS <> -1
					BEGIN
						/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
						IF @vcrKbn = 1
						BEGIN
							SET @vcrSu = -1 * @vcrSu
							SET @vcrTenpoKin = -1 * @vcrTenpoKin
							SET @vcrHonbuKin = -1 * @vcrHonbuKin
						END
						
						/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
						IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
						BEGIN
							SET @vcrSu = 0
							SET @vcrTenpoKin = 0
							SET @vcrHonbuKin = 0
						END
						
						/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
						SET @intWork_Z = 0
						SET @vcrDateShime = 0
						SELECT
							 @intWork_Z = COUNT(*)
							,@vcrDateShime = MAX(年月)
						FROM
							G_在庫F
						WHERE
							企業CD = @vcrKigyo
						AND 店舗CD = @vcrTenpo
						AND 部門CD = @vcrBumon
						AND 企業食材CD = @vcrSyokuzaiCd
						
						IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
						BEGIN	/* 在庫締年月が存在しない場合 */
							IF @intWork_Z = 0
								/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
								SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
						END
						ELSE
						BEGIN	/* 在庫締年月が存在する場合 */
							IF @intWork_Z = 0
								/* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
								SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
						END
						
						/* 最新棚卸日の取得 */
						SET @vcrDateTana_Saishin = '0000/00/00'
						SELECT
							@vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
						FROM
							G_棚卸F
						WHERE
							企業CD = @vcrKigyo
						AND 店舗CD = @vcrTenpo
						AND 部門CD = @vcrBumon
						AND 企業食材CD = @vcrSyokuzaiCd
						
						/* 処理対象期間の取得 */
						SELECT
							 @vcrGetsudo_From = 開始日
							,@vcrGetsudo_To = 終了日
						FROM
							dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
						
						/* 処理対象月最新棚卸日の取得 */
						SET @vcrDateTana = '0000/00/00'
						SELECT
							@vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
						FROM
							G_棚卸F
						WHERE
							企業CD = @vcrKigyo
						AND 店舗CD = @vcrTenpo
						AND 部門CD = @vcrBumon
						AND 企業食材CD = @vcrSyokuzaiCd
						AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
						
						/* 対象月判定 */
						IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime
							SET @TsukiKbn = 0	/* 当月 */
						ELSE 
							SET @TsukiKbn = 1	/* 翌月 */
						
						/* 在庫F更新（今回登録金額を差し引く） */
						UPDATE G_在庫F SET
							当月仕入入庫数 = 当月仕入入庫数 
							 - CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
							当月仕入入庫金額 = 当月仕入入庫金額 
							 - CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
							当月本部仕入入庫金額 = 当月本部仕入入庫金額 
							 - CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
							翌月仕入入庫数 = 翌月仕入入庫数 
							 - CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
							翌月仕入入庫金額 = 翌月仕入入庫金額 
							 - CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
							翌月本部仕入入庫金額 = 翌月本部仕入入庫金額 
							 - CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
							現在庫数 = 現在庫数 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
							現在庫金額 = 現在庫金額 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END, 
							当月棚卸出庫数 = 当月棚卸出庫数 
							 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
							当月棚卸出庫金額 = 当月棚卸出庫金額 
							 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
							翌月棚卸出庫数 = 翌月棚卸出庫数 
							 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrSu ELSE 0 END,
							翌月棚卸出庫金額 = 翌月棚卸出庫金額 
							 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrTenpoKin ELSE 0 END,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
						WHERE
							企業CD = @vcrKigyo
						AND 店舗CD = @vcrTenpo
						AND 部門CD = @vcrBumon
						AND 企業食材CD = @vcrSyokuzaiCd
						
						IF @@error <> 0 GOTO Error_RollBack
						
						/* レコードデータの読込み */
						FETCH NEXT FROM csrKoushinSyokuzai 
							  INTO @vcrKigyo,
								   @vcrTenpo,
								   @vcrBumon,
								   @vcrSyokuzaiCd,
								   @vcrSu,
								   @vcrTenpoKin,
								   @vcrHonbuKin,
								   @vcrDate,
								   @vcrKbn,
								   @vcrKeihiKbn
					END
				END
				
				/* カーソルを閉じる */
				Close csrKoushinSyokuzai
				
				/* カーソルを削除 */
				DEALLOCATE csrKoushinSyokuzai
			END
			/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(削除)を行う ココマデ */
			
			/* S_仕入伝票HF・削除 */
			DELETE  S_仕入伝票HF
			FROM    S_仕入伝票HF
			INNER JOIN
				S_入出荷予定伝票HF
			ON
				S_仕入伝票HF.企業CD = S_入出荷予定伝票HF.企業CD 
			AND S_仕入伝票HF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
			WHERE
				S_仕入伝票HF.企業CD = @vcrKigyo_Den
			AND S_仕入伝票HF.企業伝票番号 = @vcrDenpyoNo
			
			/* S_仕入伝票ｻﾌﾞHF・削除 */
			DELETE  S_仕入伝票ｻﾌﾞHF
			FROM    S_仕入伝票ｻﾌﾞHF
			INNER JOIN
				S_入出荷予定伝票HF
			ON
				S_仕入伝票ｻﾌﾞHF.企業CD = S_入出荷予定伝票HF.企業CD 
			AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
			WHERE
				S_仕入伝票ｻﾌﾞHF.企業CD = @vcrKigyo_Den
			AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = @vcrDenpyoNo
			
			/* S_仕入伝票MF・削除 */
			DELETE  S_仕入伝票MF
			FROM    S_仕入伝票MF
			INNER JOIN
				S_入出荷予定伝票HF
			ON
				S_仕入伝票MF.企業CD = S_入出荷予定伝票HF.企業CD 
			AND S_仕入伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
			WHERE
				S_仕入伝票MF.企業CD = @vcrKigyo_Den
			AND S_仕入伝票MF.企業伝票番号 = @vcrDenpyoNo
			
			/* S_仕入伝票ｻﾌﾞMF・削除 */
			DELETE  [S_仕入伝票ｻﾌﾞMF]
			FROM    [S_仕入伝票ｻﾌﾞMF]
			INNER JOIN
				S_入出荷予定伝票HF
			ON
				[S_仕入伝票ｻﾌﾞMF].企業CD = S_入出荷予定伝票HF.企業CD 
			AND [S_仕入伝票ｻﾌﾞMF].企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
			WHERE
				[S_仕入伝票ｻﾌﾞMF].企業CD = @vcrKigyo_Den
			AND [S_仕入伝票ｻﾌﾞMF].企業伝票番号 = @vcrDenpyoNo
			
			/* S_仕入伝票HFへの登録 */
			INSERT INTO S_仕入伝票HF 
			(
				企業CD,
				企業伝票番号,
				元企業伝票番号,
				仕入先伝票番号,
				店舗CD,
				部門CD,
				仕入先CD,
				仕入先営業所CD,
				科目CD,
				発注日,
				仕入日,
				精算仕入日,
				検品区分,
				伝票区分,
				支払区分,
				店舗伝票合計金額,
				店舗伝票外税対象金額,
				店舗伝票外税消費税金額,
				伝票合計金額,
				伝票外税対象金額,
				伝票外税消費税金額,
				検品日時,
				摘要設定,
				ﾕｰｻﾞID,
				更新日付,
				返品元年月,
                旧税率ﾌﾗｸﾞ,
                店舗伝票外税対象金額_標準税率対象,
                店舗伝票外税対象金額_軽減税率対象,
                店舗伝票外税消費税金額_標準税率対象,
                店舗伝票外税消費税金額_軽減税率対象,
                伝票外税対象金額_標準税率対象,
                伝票外税対象金額_軽減税率対象,
                伝票外税消費税金額_標準税率対象,
                伝票外税消費税金額_軽減税率対象
			)
			SELECT
				S_入出荷予定伝票HF.企業CD,
				S_入出荷予定伝票HF.企業伝票番号,
				S_入出荷予定伝票HF.元企業伝票番号,
				S_入出荷予定伝票HF.仕入先伝票番号,
				S_入出荷予定伝票HF.店舗CD,
				S_入出荷予定伝票HF.部門CD,
				S_入出荷予定伝票HF.仕入先CD,
				S_入出荷予定伝票HF.仕入先営業所CD,
				S_入出荷予定伝票HF.科目CD,
				S_入出荷予定伝票HF.発注日,
				S_入出荷予定伝票HF.仕入日,
				S_入出荷予定伝票HF.精算仕入日,
				S_入出荷予定伝票HF.検品区分,
				S_入出荷予定伝票HF.伝票区分,
				S_入出荷予定伝票HF.支払区分,
				S_入出荷予定伝票HF.店舗伝票合計金額,
				S_入出荷予定伝票HF.店舗伝票外税対象金額,
				S_入出荷予定伝票HF.店舗伝票外税消費税金額,
				S_入出荷予定伝票HF.伝票合計金額,
				S_入出荷予定伝票HF.伝票外税対象金額,
				S_入出荷予定伝票HF.伝票外税消費税金額,
				@varSysDate,
				S_入出荷予定伝票HF.摘要設定,
				@UserID,
				@varSysDate,
				S_入出荷予定伝票HF.返品元年月,
                S_入出荷予定伝票HF.旧税率ﾌﾗｸﾞ,
                S_入出荷予定伝票HF.店舗伝票外税対象金額_標準税率対象,
                S_入出荷予定伝票HF.店舗伝票外税対象金額_軽減税率対象,
                S_入出荷予定伝票HF.店舗伝票外税消費税金額_標準税率対象,
                S_入出荷予定伝票HF.店舗伝票外税消費税金額_軽減税率対象,
                S_入出荷予定伝票HF.伝票外税対象金額_標準税率対象,
                S_入出荷予定伝票HF.伝票外税対象金額_軽減税率対象,
                S_入出荷予定伝票HF.伝票外税消費税金額_標準税率対象,
                S_入出荷予定伝票HF.伝票外税消費税金額_軽減税率対象
			FROM
				S_入出荷予定伝票HF 
			WHERE
				S_入出荷予定伝票HF.企業CD = @vcrKigyo_Den
			AND S_入出荷予定伝票HF.企業伝票番号 = @vcrDenpyoNo
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* S_仕入伝票ｻﾌﾞHFへの登録 */
			INSERT INTO S_仕入伝票ｻﾌﾞHF 
			(
				企業CD,
				企業伝票番号,
				配送ﾊﾟﾀｰﾝCD,
				消費税率,
				伝票内税消費税金額,
				店舗伝票内税消費税金額,
				ﾕｰｻﾞID,
				更新日付,
                消費税率_軽減,
                店舗伝票内税対象金額,
                店舗伝票内税対象金額_標準税率対象,
                店舗伝票内税対象金額_軽減税率対象,
                店舗伝票内税消費税金額_標準税率対象,
                店舗伝票内税消費税金額_軽減税率対象,
                伝票内税対象金額,
                伝票内税対象金額_標準税率対象,
                伝票内税対象金額_軽減税率対象,
                伝票内税消費税金額_標準税率対象,
                伝票内税消費税金額_軽減税率対象,
                伝票非課税対象金額,
                店舗伝票非課税対象金額
			)
			SELECT
				S_入出荷予定伝票ｻﾌﾞHF.企業CD,
				S_入出荷予定伝票ｻﾌﾞHF.企業伝票番号,
				S_入出荷予定伝票ｻﾌﾞHF.配送ﾊﾟﾀｰﾝCD,
				S_入出荷予定伝票ｻﾌﾞHF.消費税率,
				S_入出荷予定伝票ｻﾌﾞHF.伝票内税消費税金額,
				S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税消費税金額,
				@UserID,
				@varSysDate,
                S_入出荷予定伝票ｻﾌﾞHF.消費税率_軽減,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税対象金額,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税消費税金額_標準税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票内税消費税金額_軽減税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.伝票内税対象金額,
                S_入出荷予定伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象,
                S_入出荷予定伝票ｻﾌﾞHF.伝票非課税対象金額,
                S_入出荷予定伝票ｻﾌﾞHF.店舗伝票非課税対象金額
			FROM
				S_入出荷予定伝票ｻﾌﾞHF
			WHERE	
				S_入出荷予定伝票ｻﾌﾞHF.企業CD = @vcrKigyo_Den
			AND S_入出荷予定伝票ｻﾌﾞHF.企業伝票番号 = @vcrDenpyoNo
			
			IF @@error <> 0 GOTO Error_RollBack
			
			SET @ExecuteNo = 2		/*実行番号ｾｯﾄ*/
			
			/* S_仕入伝票MFへの登録 */
			INSERT INTO S_仕入伝票MF 
			(
				企業CD,
				企業伝票番号,
				行番号,
				企業食材CD,
				業者食材CD,
				発注数量,
				出荷数量,
				仕入数量,
				店舗仕入単価,
				店舗仕入金額,
				仕入単価,
				仕入金額,
				摘要CD,
				摘要文言,
				ﾕｰｻﾞID,
				更新日付,
				消費税区分,
                消費税率区分,
                税抜単価,
                店舗税抜単価,
                単価消費税,
                店舗単価消費税
			)
			SELECT
				S_入出荷予定伝票MF.企業CD,
				S_入出荷予定伝票MF.企業伝票番号,
				S_入出荷予定伝票MF.行番号,
				S_入出荷予定伝票MF.企業食材CD,
				S_入出荷予定伝票MF.業者食材CD,
				S_入出荷予定伝票MF.発注数量,
				S_入出荷予定伝票MF.出荷数量,
				S_入出荷予定伝票MF.仕入数量,
				S_入出荷予定伝票MF.店舗仕入単価,
				S_入出荷予定伝票MF.店舗仕入金額,
				S_入出荷予定伝票MF.仕入単価,
				S_入出荷予定伝票MF.仕入金額,
				S_入出荷予定伝票MF.摘要CD,
				S_入出荷予定伝票MF.摘要文言,
				@UserID,
				@varSysDate,
				S_入出荷予定伝票MF.消費税区分,
                S_入出荷予定伝票MF.消費税率区分,
                S_入出荷予定伝票MF.税抜単価,
                S_入出荷予定伝票MF.店舗税抜単価,
                S_入出荷予定伝票MF.単価消費税,
                S_入出荷予定伝票MF.店舗単価消費税
			FROM
				S_入出荷予定伝票MF 
			WHERE
				S_入出荷予定伝票MF.企業CD = @vcrKigyo_Den
			AND S_入出荷予定伝票MF.企業伝票番号 = @vcrDenpyoNo
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* S_仕入伝票ｻﾌﾞMFへの登録 */
			/*   [M_発注ｺﾝﾄﾛｰﾙ].[ｿﾌﾒﾘ使用ﾌﾗｸﾞ]≠1の場合、０件登録になる */
			/*   [M_発注ｺﾝﾄﾛｰﾙ].[使用日利用区分]＝0の場合、０件登録になる */			
			INSERT INTO [S_仕入伝票ｻﾌﾞMF] 
			(
				 [企業CD]
				,[企業伝票番号]
				,[行番号]
				,[発注書兼納品書番号]
				,[実施日]
				,[食種名]
				,[提供時間CD]
				,[料理名]
				,[発注者]
				,[責任者]
				,[小分け行番号]
				,[ﾕｰｻﾞID]
				,[更新日付]
			)
			SELECT
				 [企業CD]
				,[企業伝票番号]
				,[行番号]
				,[発注書兼納品書番号]
				,[実施日]
				,[食種名]
				,[提供時間CD]
				,[料理名]
				,[発注者]
				,[責任者]
				,[小分け行番号]
				,@UserID AS [ﾕｰｻﾞID]
				,@varSysDate AS [更新日付]
			FROM
				[S_入出荷予定伝票ｻﾌﾞMF]
			WHERE
				[企業CD] = @vcrKigyo_Den
			AND [企業伝票番号] = @vcrDenpyoNo
			
			
			/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(追加)を行う */
			IF NOT @chkKigyo IS NULL
			BEGIN
				SET @ExecuteNo = 3		/*実行番号ｾｯﾄ*/
				
				/* 在庫調整(追加) */
				DECLARE csrKoushinSyokuzai CURSOR FOR 
				SELECT
					 S_入出荷予定伝票HF.企業CD
					,S_入出荷予定伝票HF.店舗CD
					,S_入出荷予定伝票HF.部門CD
					,企業食材CD
					,SUM(S_入出荷予定伝票MF.仕入数量) AS 数量
					,SUM(S_入出荷予定伝票MF.店舗仕入金額) AS 店舗仕入金額
					,SUM(S_入出荷予定伝票MF.仕入金額) AS 本部仕入金額
					,MAX(S_入出荷予定伝票MF.店舗仕入単価) AS 店舗仕入単価
					,MAX(S_入出荷予定伝票MF.仕入単価) AS 本部仕入単価
					,S_入出荷予定伝票HF.精算仕入日
					,S_入出荷予定伝票HF.伝票区分
					,M_科目.経費区分
				FROM
					S_入出荷予定伝票HF 
				INNER JOIN
					S_入出荷予定伝票MF
				ON
					S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD
				AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
				LEFT JOIN
					M_科目
				ON
					S_入出荷予定伝票HF.企業CD=M_科目.企業CD 
				AND S_入出荷予定伝票HF.科目CD=M_科目.科目CD 
				WHERE 
					S_入出荷予定伝票HF.企業CD = @vcrKigyo_Den
				AND S_入出荷予定伝票HF.企業伝票番号 = @vcrDenpyoNo
				GROUP BY
					 S_入出荷予定伝票HF.企業CD
					,S_入出荷予定伝票HF.店舗CD
					,S_入出荷予定伝票HF.部門CD
					,企業食材CD
					,CASE WHEN S_入出荷予定伝票MF.仕入数量 > 0 THEN 0 ELSE 1 END
					,S_入出荷予定伝票HF.精算仕入日
					,S_入出荷予定伝票HF.伝票区分
					,M_科目.経費区分
				ORDER BY
					 S_入出荷予定伝票HF.企業CD
					,S_入出荷予定伝票HF.店舗CD
					,S_入出荷予定伝票HF.部門CD
					,S_入出荷予定伝票HF.精算仕入日
					,企業食材CD
					,CASE WHEN S_入出荷予定伝票MF.仕入数量 > 0 THEN 0 ELSE 1 END
				
				/* カーソルのオープン */
				OPEN csrKoushinSyokuzai
				
				/* レコードデータの読込み */
				FETCH NEXT FROM csrKoushinSyokuzai 
					  INTO @vcrKigyo,
						   @vcrTenpo,
						   @vcrBumon,
						   @vcrSyokuzaiCd,
						   @vcrSu,
						   @vcrTenpoKin,
						   @vcrHonbuKin,
						   @vcrTenpoTan,
						   @vcrHonbuTan,
						   @vcrDate,
						   @vcrKbn,
						   @vcrKeihiKbn
				
				/* 対象食材がある場合のみ処理 */
				IF @@FETCH_STATUS <> -1 
				BEGIN
					WHILE @@FETCH_STATUS <> -1
					BEGIN
						/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
						IF @vcrKbn = 1
						BEGIN
							SET @vcrSu = -1 * @vcrSu
							SET @vcrTenpoKin = -1 * @vcrTenpoKin
							SET @vcrHonbuKin = -1 * @vcrHonbuKin
						END
						
						/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
						IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
						BEGIN
							SET @vcrSu = 0
							SET @vcrTenpoKin = 0
							SET @vcrHonbuKin = 0
						END
						
						/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
						SET @intWork_Z = 0
						SET @vcrDateShime = 0
						SELECT
							 @intWork_Z = COUNT(*)
							,@vcrDateShime = MAX(年月)
							,@vcrTouLastShiireDate = ISNULL(MAX(当月末最終仕入日), '')
							,@vcrYokuLastShiireDate = ISNULL(MAX(翌月末最終仕入日), '')
						FROM
							G_在庫F
						WHERE
							企業CD = @vcrKigyo
						AND 店舗CD = @vcrTenpo
						AND 部門CD = @vcrBumon
						AND 企業食材CD = @vcrSyokuzaiCd
						
						IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
						BEGIN
							/* 在庫締年月が存在しない場合 */
							IF @intWork_Z = 0
								/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
								SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
						END
						ELSE
						BEGIN
							/* 在庫締年月が存在する場合 */
							IF @intWork_Z = 0
								/* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
								SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
						END
						
						/* 対象月判定 */
						IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime
							SET @TsukiKbn = 0	/* 当月 */
						ELSE 
							SET @TsukiKbn = 1	/* 翌月 */
						IF @vcrDate_Prev <> ''
						BEGIN
							IF dbo.fn_GetGetsudo(@vcrDate_Prev,@intKessan,@intGetudoFlg) = @vcrDateShime 
								SET @TsukiKbn_Prev = 0	/* 当月 */
							ELSE
								SET @TsukiKbn_Prev = 1	/* 翌月 */
						END
						
						/* 在庫F登録・更新 */
						IF @intWork_Z = 0
						BEGIN
							IF @vcrSu <> 0
							BEGIN
								/* 在庫ファイルが存在しない場合、仕入数量≠０ならば、G_在庫Fへ登録 */
								INSERT INTO G_在庫F
								(
									 企業CD
									,店舗CD
									,部門CD
									,企業食材CD
									,年月
									,当月仕入入庫数
									,当月仕入入庫金額
									,翌月仕入入庫数
									,翌月仕入入庫金額
									,現在庫数
									,現在庫金額
									,現移動平均単価
									,当月末最終仕入日
									,当月末本部最終仕入単価
									,当月末最終仕入単価
									,当月本部仕入入庫金額
									,翌月末最終仕入日
									,翌月末本部最終仕入単価
									,翌月末最終仕入単価
									,翌月本部仕入入庫金額
									,ﾕｰｻﾞID
									,更新日付
								)
								VALUES
								(
									 @vcrKigyo
									,@vcrTenpo
									,@vcrBumon
									,@vcrSyokuzaiCd
									,@vcrDateShime
									,CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END
									,CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END
									,CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END
									,CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END
									,@vcrSu
									,@vcrTenpoKin
									,ROUND((CASE WHEN @vcrSu = 0 THEN 0 ELSE @vcrTenpoKin / @vcrSu END), 2)
									,CASE WHEN @TsukiKbn = 0 THEN @vcrDate ELSE NULL END
									,@vcrHonbuTan
									,@vcrTenpoTan
									,CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END
									,@vcrDate
									,@vcrHonbuTan
									,@vcrTenpoTan
									,CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END
									,@UserID
									,@varSysDate
								)
							END
						END
						ELSE
						BEGIN
							/* 最新棚卸日の取得 */
							SET @vcrDateTana_Saishin = '0000/00/00'
							SELECT
								@vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
							FROM
								G_棚卸F
							WHERE
								企業CD = @vcrKigyo
							AND 店舗CD = @vcrTenpo
							AND 部門CD = @vcrBumon
							AND 企業食材CD = @vcrSyokuzaiCd
							
							/* 処理対象期間の取得 */
							SELECT
								 @vcrGetsudo_From = 開始日
								,@vcrGetsudo_To = 終了日
							FROM
								dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
							
							/* 処理対象月最新棚卸日の取得 */
							SET @vcrDateTana = '0000/00/00'
							SELECT
								@vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
							FROM
								G_棚卸F
							WHERE
								企業CD = @vcrKigyo
							AND 店舗CD = @vcrTenpo
							AND 部門CD = @vcrBumon
							AND 企業食材CD = @vcrSyokuzaiCd
							AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
							
							/* 在庫F更新前判定・最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
							SET @intUpdateTypeOfLastShiire = dbo.fn_GetUpdateTypeOfLastShiire(@vcrKbn, @vcrSu, @vcrDate, @vcrDate_Prev, @TsukiKbn, @TsukiKbn_Prev, @vcrTouLastShiireDate, @vcrYokuLastShiireDate)
							
							IF NOT(@intUpdateTypeOfLastShiire = 0 AND @vcrSu = 0)
							BEGIN
								/* 在庫F更新（今回登録金額を加算） */
								UPDATE G_在庫F SET
									当月仕入入庫数		 = 当月仕入入庫数 
														 + CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
									当月仕入入庫金額	 = 当月仕入入庫金額 
														 + CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
									当月本部仕入入庫金額 = 当月本部仕入入庫金額 
														 + CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
									翌月仕入入庫数		 = 翌月仕入入庫数 
														 + CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
									翌月仕入入庫金額	 = 翌月仕入入庫金額 
														 + CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
									翌月本部仕入入庫金額 = 翌月本部仕入入庫金額 
														 + CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
									現在庫数			 = 現在庫数
														 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
									現在庫金額			 = 現在庫金額
														 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END,
									現移動平均単価		 = ROUND((CASE WHEN (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) = 0
																  THEN 0
																  ELSE (現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END)
																       / (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END)
																  END
																),2),
									当月棚卸出庫数		 = 当月棚卸出庫数 
														 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
									当月棚卸出庫金額	 = 当月棚卸出庫金額 
														 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
									翌月棚卸出庫数		 = 翌月棚卸出庫数 
														 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
														   THEN @vcrSu
														   ELSE 0
														   END,
									翌月棚卸出庫金額	 = 翌月棚卸出庫金額 
														 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
														   THEN @vcrTenpoKin
														   ELSE 0
														   END,
									当月末最終仕入日
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
											THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
											ELSE 当月末最終仕入日
											END,
									当月末本部最終仕入単価
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
											THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
											ELSE 当月末本部最終仕入単価
											END,
									当月末最終仕入単価
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
											THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
											ELSE 当月末最終仕入単価
											END,
									翌月末最終仕入日
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
											THEN @vcrDate
											ELSE 翌月末最終仕入日
											END,
									翌月末本部最終仕入単価
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
											THEN @vcrHonbuTan
											ELSE 翌月末本部最終仕入単価
											END,
									翌月末最終仕入単価
										  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
											THEN @vcrTenpoTan
											ELSE 翌月末最終仕入単価
											END,
									ﾕｰｻﾞID = @UserID,
									更新日付 = @varSysDate
								WHERE
									企業CD = @vcrKigyo
								AND 店舗CD = @vcrTenpo
								AND 部門CD = @vcrBumon
								AND 企業食材CD = @vcrSyokuzaiCd
								
								IF @@error <> 0 GOTO Error_RollBack
							END
							
							IF @intUpdateTypeOfLastShiire = 2
							BEGIN
								/* 既存仕入伝票データで最終仕入を更新 */
								SET @vcrTouLastShiireDate = NULL
								SET @vcrTouLastHonbuTanka = NULL
								SET @vcrTouLastTenpoTanka = NULL
								SET @vcrYokuLastShiireDate = NULL
								SET @vcrYokuLastHonbuTanka = NULL
								SET @vcrYokuLastTenpoTanka = NULL
								
								/* 当月最終仕入情報取得 */
								SELECT TOP 1
									 @vcrTouLastShiireDate = [S_仕入伝票HF].[精算仕入日]
									,@vcrTouLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
									,@vcrTouLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
								FROM
									[S_仕入伝票HF]
								INNER JOIN
									[S_仕入伝票MF]
								ON
									[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
								AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
								WHERE
									[S_仕入伝票HF].[企業CD] = @vcrKigyo
								AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
								AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
								AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
								AND [S_仕入伝票MF].[仕入数量] > 0
								AND [S_仕入伝票HF].[伝票区分] = 0
								AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
								ORDER BY
									 [S_仕入伝票HF].[精算仕入日] DESC
									,[S_仕入伝票HF].[更新日付] DESC
								
								/* 翌月範囲 */
								SELECT
									 @vcrGetsudoNext_From = 開始日
									,@vcrGetsudoNext_To = 終了日
								FROM
									dbo.fn_GetGetsudoHanni(CONVERT(VARCHAR(7), DATEADD(m,1,CONVERT(datetime,@vcrDateShime + '/01')), 111),@intKessan,@intGetudoFlg)
								
								/* 当月～翌月最終仕入情報取得 */
								SELECT TOP 1
									 @vcrYokuLastShiireDate = [S_仕入伝票HF].[精算仕入日]
									,@vcrYokuLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
									,@vcrYokuLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
								FROM
									[S_仕入伝票HF]
								INNER JOIN
									[S_仕入伝票MF]
								ON
									[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
								AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
								WHERE
									[S_仕入伝票HF].[企業CD] = @vcrKigyo
								AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
								AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
								AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
								AND [S_仕入伝票MF].[仕入数量] > 0
								AND [S_仕入伝票HF].[伝票区分] = 0
								AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudoNext_To
								ORDER BY
									 [S_仕入伝票HF].[精算仕入日] DESC
									,[S_仕入伝票HF].[更新日付] DESC
								
								/* 在庫F更新（最終仕入） */
								UPDATE G_在庫F SET
									 当月末最終仕入日		= @vcrTouLastShiireDate
									,当月末本部最終仕入単価	= ISNULL(@vcrTouLastHonbuTanka, 前月末最終仕入単価)
									,当月末最終仕入単価		= ISNULL(@vcrTouLastTenpoTanka, 前月末本部最終仕入単価)
									,翌月末最終仕入日		= @vcrYokuLastShiireDate
									,翌月末本部最終仕入単価	= ISNULL(@vcrYokuLastHonbuTanka, 前月末最終仕入単価)
									,翌月末最終仕入単価		= ISNULL(@vcrYokuLastTenpoTanka, 前月末本部最終仕入単価)
									,ﾕｰｻﾞID = @UserID
									,更新日付 = @varSysDate
								WHERE
									企業CD = @vcrKigyo
								AND 店舗CD = @vcrTenpo
								AND (部門CD = @vcrBumon OR @vcrTankaKbnS = 1)
								AND 企業食材CD = @vcrSyokuzaiCd
							END
						END
						
						IF @@error <> 0 GOTO Error_RollBack
						
						IF @vcrTankaKbnS = 1 AND ((@intWork_Z = 0 AND @vcrSu <> 0) OR @intUpdateTypeOfLastShiire = 1)
						BEGIN
							/* 単価計算区分2=1（店舗単位）の場合、他部門の最終仕入単価情報を更新 */
							UPDATE G_在庫F SET
								当月末最終仕入日
									  = CASE WHEN @TsukiKbn = 0
										THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
										ELSE 当月末最終仕入日
										END,
								当月末本部最終仕入単価
									  = CASE WHEN  @TsukiKbn = 0
										THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
										ELSE 当月末本部最終仕入単価
										END,
								当月末最終仕入単価
									  = CASE WHEN  @TsukiKbn = 0
										THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
										ELSE 当月末最終仕入単価
										END,
								翌月末最終仕入日
									  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
										THEN @vcrDate
										ELSE 翌月末最終仕入日
										END,
								翌月末本部最終仕入単価
									  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
										THEN @vcrHonbuTan
										ELSE 翌月末本部最終仕入単価
										END,
								翌月末最終仕入単価
									  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
										THEN @vcrTenpoTan
										ELSE 翌月末最終仕入単価
										END,
								ﾕｰｻﾞID = @UserID,
								更新日付 = @varSysDate
							WHERE
								企業CD = @vcrKigyo
							AND 店舗CD = @vcrTenpo
							AND 部門CD <> @vcrBumon
							AND 企業食材CD = @vcrSyokuzaiCd
							
							IF @@error <> 0 GOTO Error_RollBack
						END
						
						/* レコードデータの読込み */
						FETCH NEXT FROM csrKoushinSyokuzai 
							  INTO @vcrKigyo,
								   @vcrTenpo,
								   @vcrBumon,
								   @vcrSyokuzaiCd,
								   @vcrSu,
								   @vcrTenpoKin,
								   @vcrHonbuKin,
								   @vcrTenpoTan,
								   @vcrHonbuTan,
								   @vcrDate,
								   @vcrKbn,
								   @vcrKeihiKbn
					END
				END
				
				/* カーソルを閉じる */
				Close csrKoushinSyokuzai
				
				/* カーソルを削除 */
				DEALLOCATE csrKoushinSyokuzai
			END
			
			UPDATE S_入出荷予定伝票HF SET
				検品ﾌﾗｸﾞ = 1,
				出荷修正ﾌﾗｸﾞ = 0,
				検品日時 = @varSysDate,
				ﾕｰｻﾞID = @UserID
			FROM
				S_入出荷予定伝票HF 
			WHERE 
				S_入出荷予定伝票HF.企業CD = @vcrKigyo_Den
			AND S_入出荷予定伝票HF.企業伝票番号 = @vcrDenpyoNo
			
			SELECT @intError = @@error,@numCnt = @numCnt + @@rowcount
			
			IF @intError <> 0 GOTO Error_RollBack
			
			COMMIT TRANSACTION		/* コミット */
			
			/* レコードデータの読込み */
			FETCH NEXT FROM csrKoushinDenpyo 
				  INTO @vcrKigyo_Den,
					   @vcrDenpyoNo
		END
		/* 企業伝票番号のループここまで */
	END
	
	/* カーソルを閉じる */
	Close csrKoushinDenpyo
	
	/* カーソルを削除 */
	DEALLOCATE csrKoushinDenpyo	
	
	/* 正常終了 */
	RETURN 0
	
/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	
	RETURN @ExecuteNo
	
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

