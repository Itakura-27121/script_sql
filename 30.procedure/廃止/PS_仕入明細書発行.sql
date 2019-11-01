SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



DROP  PROCEDURE PS_仕入明細書_発行

GO



CREATE                     PROCEDURE PS_仕入明細書_発行
	 @varSessionID varchar(20)		/* ｾｯｼｮﾝID */
	,@varSysDate varchar(19)		/* 作成日時 */
	,@intGyoshaCdF int				/* 業者CD(FROM) */
	,@intGyoshaCdT int				/* 業者CD(TO) */
	,@intKigyouCd int				/* 企業CD */
	,@intTenpoCdF int				/* 店舗CD(FROM)*/
	,@intTenpoCdT int				/* 店舗CD(TO)*/
	,@varDateF varchar(10)			/* 精算仕入日FROM */
	,@varDateT varchar(10)			/* 精算仕入日TO */
	,@intHakkoKbn int				/* 発行区分【0：発行  1：再発行 2:返品入力後発行】 */
	,@varMeisaiData varchar(5000)	/* 明細データ（企業CD・伝票番号） */
	,@intMeisaiCnt int				/* 明細カウント */
	,@varUserID varchar(8)			/* ﾕｰｻﾞｰID */


AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PS_仕入明細書_発行
//  版数	: 001
//  機能概要: 仕入伝票からﾃﾞｰﾀを抽出（レポート用）
//  引数	: 	@varSessionID	ｾｯｼｮﾝID
				@varSysDate		作成日時
				@intGyoshaCdF 	業者CD(FROM)
				@intGyoshaCdT 	業者CD(TO)
				@intKigyouCd 	企業CD
				@intTenpoCdF 	店舗CD(FROM)
				@intTenpoCdT 	店舗CD(TO)
				@varDateF 		精算仕入日（FROM）
				@varDateT 		精算仕入日（TO）
				@intHakkoKbn	発行区分【0：発行   1：再発行】
				@varMeisaiData	明細データ（企業CD・伝票番号）			
				@intMeisaiCnt 	明細カウント
				@varUserID 		ﾕｰｻﾞｰID
//  戻り値	:
//  備考	:
//  更新履歴　: 2002/08/28 	Rev 1.0.0 	by 山村
//  更新履歴　: 2002/09/10 	Rev 1.1.0 	by 山村 ﾌｪｰｽﾞ2を追加
//  更新履歴 　　: 2006/12/12 廃止 Yamamura.
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

--SET NoCount ON
--
--
--/*------------------*/
--/*       定義       	     */
--/*------------------*/
--
--DECLARE @intKigyoCd int				/* 企業CD */
--DECLARE @intDenpyo int				/* 伝票番号 */
--DECLARE @numIdx int				/* ループカウンタ */
--DECLARE @numStart int				/* 開始文字位置 */
--DECLARE @varSystemDate varchar(19)		/* ｼｽﾃﾑ日付 */
--
--/*------------------*/
--/*       処理      	     */
--/*------------------*/
--
--
--
--BEGIN TRANSACTION	/* トランザクション */
--
--	SET @varSystemDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
--
--/* 発行 */
--IF (@intHakkoKbn=0)
--	BEGIN
--	/* ワークテーブルにデータ追加 */
--		INSERT INTO WS_仕入明細書 ( 
--				企業CD, 
--				SESSIONID,
--				作成日時,
--				店舗CD,
--				部門CD,
--				伝票番号,
--				伝票区分,
--				仕入先CD,
--				営業所CD,
--				精算仕入日,
--				仕入日,
--				行番号,
--				企業食材CD,
--				発注数量,
--				仕入数,
--				店舗単価,
--				店舗金額 )		
--		SELECT
--			S_仕入伝票HF.企業CD,
--			@varSessionID,
--			@varSysDate,
--			S_仕入伝票HF.店舗CD,
--			S_仕入伝票HF.部門CD,
--			S_仕入伝票HF.企業伝票番号,
--			CASE WHEN S_仕入伝票HF.伝票区分=1 THEN '返品' WHEN S_仕入伝票HF.伝票区分=3 THEN '値引' ELSE '' END,
--			S_仕入伝票HF.仕入先CD,
--			S_仕入伝票HF.仕入先営業所CD,
--			S_仕入伝票HF.精算仕入日,
--			S_仕入伝票HF.仕入日,
--			S_仕入伝票MF.行番号,
--			S_仕入伝票MF.企業食材CD,
--			S_仕入伝票MF.発注数量,
--			S_仕入伝票MF.仕入数量 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END,
--			S_仕入伝票MF.店舗仕入単価,
--			S_仕入伝票MF.店舗仕入金額 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END
--		FROM 
--			S_仕入伝票HF INNER JOIN S_仕入伝票MF 
--		    ON (S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD) 
--		  AND (S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号)
--		WHERE
--			S_仕入伝票HF.企業CD = @intKigyouCd
--		AND	S_仕入伝票HF.店舗CD BETWEEN @intTenpoCdF AND @intTenpoCdT
--		AND	S_仕入伝票HF.仕入先CD BETWEEN @intGyoshaCdF AND @intGyoshaCdT
--		AND	S_仕入伝票HF.精算仕入日 BETWEEN @varDateF AND @varDateT
--		AND	S_仕入伝票HF.伝票発行区分=@intHakkoKbn	
--		AND	S_仕入伝票HF.伝票区分=1	
--
--		IF @@error <> 0 GOTO Error_RollBack
--
--		/* 仕入伝票（伝票発行区分・更新日付）更新 */
--		UPDATE
--			S_仕入伝票HF
--		SET
--			S_仕入伝票HF.伝票発行区分 = 1,
--			S_仕入伝票HF.ﾕｰｻﾞID = @varUserID,
--			S_仕入伝票HF.更新日付 = @varSystemDate
--		WHERE
--			S_仕入伝票HF.企業CD = @intKigyouCd
--		AND	S_仕入伝票HF.店舗CD BETWEEN @intTenpoCdF AND @intTenpoCdT
--		AND	S_仕入伝票HF.仕入先CD BETWEEN @intGyoshaCdF AND @intGyoshaCdT
--		AND	S_仕入伝票HF.精算仕入日 BETWEEN @varDateF AND @varDateT
--		AND	S_仕入伝票HF.伝票発行区分=@intHakkoKbn	
--
--		IF @@error <> 0 GOTO Error_RollBack
--	END
--ELSE
--	BEGIN
--	IF (@intHakkoKbn=2) /*返品入力後発行*/
--		BEGIN
--			SET @intDenpyo=CONVERT(numeric,@varMeisaiData)	/* 伝票番号 */
--			/* ワークテーブルにデータ追加（仕入伝票） */
--			INSERT INTO WS_仕入明細書 ( 
--					企業CD, 
-- 					SESSIONID,
--					作成日時,
--					店舗CD,
--					部門CD,
--					伝票番号,
--					伝票区分,
--					仕入先CD,
--					営業所CD,
--					精算仕入日,
--					仕入日,
--					行番号,
--					企業食材CD,
--					発注数量,
--					仕入数,
--					店舗単価,
--					店舗金額 )		
--			SELECT
--				S_仕入伝票HF.企業CD,
--				@varSessionID,
--				@varSysDate,
--				S_仕入伝票HF.店舗CD,
--				S_仕入伝票HF.部門CD,
--				S_仕入伝票HF.企業伝票番号,
--				CASE WHEN S_仕入伝票HF.伝票区分=1 THEN '返品' WHEN S_仕入伝票HF.伝票区分=3 THEN '値引' ELSE '' END,
--				S_仕入伝票HF.仕入先CD,
--				S_仕入伝票HF.仕入先営業所CD,
--				S_仕入伝票HF.精算仕入日,
--				S_仕入伝票HF.仕入日,
--				S_仕入伝票MF.行番号,
--				S_仕入伝票MF.企業食材CD,
--				S_仕入伝票MF.発注数量,
--				S_仕入伝票MF.仕入数量 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END,
--				S_仕入伝票MF.店舗仕入単価,
--				S_仕入伝票MF.店舗仕入金額 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END
--			FROM 
--				S_仕入伝票HF INNER JOIN S_仕入伝票MF 
--			    ON (S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD) 
--			  AND (S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号)
--			WHERE
--				S_仕入伝票HF.企業CD = @intKigyouCd
--			AND	S_仕入伝票HF.企業伝票番号 = @intDenpyo
--
--			IF @@error <> 0 GOTO Error_RollBack
--
--			/* 仕入伝票（伝票発行区分・更新日付）更新 */
--			UPDATE
--				S_仕入伝票HF
--			SET
--				S_仕入伝票HF.伝票発行区分 = 1,
--				S_仕入伝票HF.ﾕｰｻﾞID = @varUserID,
--				S_仕入伝票HF.更新日付 = @varSystemDate
--			WHERE
--				S_仕入伝票HF.企業CD = @intKigyouCd
--			AND	S_仕入伝票HF.企業伝票番号 = @intDenpyo
--
--			IF @@error <> 0 GOTO Error_RollBack
--
--		END
--	ELSE
--		BEGIN
--		SET @numIdx = 1
--		SET @numStart = 1
--		WHILE @numIdx <= @intMeisaiCnt
--			BEGIN
--				SET @intKigyoCd=CONVERT(numeric,SUBSTRING(@varMeisaiData,@numStart,8))	/* 企業CD */
--				SET @intDenpyo=CONVERT(numeric,SUBSTRING(@varMeisaiData,@numStart+8,8))	/* 伝票番号 */
--
--				/* ワークテーブルにデータ追加（仕入伝票） */
--				INSERT INTO WS_仕入明細書 ( 
--						企業CD, 
--	 					SESSIONID,
--						作成日時,
--						店舗CD,
--						部門CD,
--						伝票番号,
--						伝票区分,
--						仕入先CD,
--						営業所CD,
--						精算仕入日,
--						仕入日,
--						行番号,
--						企業食材CD,
--						発注数量,
--						仕入数,
--						店舗単価,
--						店舗金額 )		
--				SELECT
--					S_仕入伝票HF.企業CD,
--					@varSessionID,
--					@varSysDate,
--					S_仕入伝票HF.店舗CD,
--					S_仕入伝票HF.部門CD,
--					S_仕入伝票HF.企業伝票番号,
--					CASE WHEN S_仕入伝票HF.伝票区分=1 THEN '返品' WHEN S_仕入伝票HF.伝票区分=3 THEN '値引' ELSE '' END,
--					S_仕入伝票HF.仕入先CD,
--					S_仕入伝票HF.仕入先営業所CD,
--					S_仕入伝票HF.精算仕入日,
--					S_仕入伝票HF.仕入日,
--					S_仕入伝票MF.行番号,
--					S_仕入伝票MF.企業食材CD,
--					S_仕入伝票MF.発注数量,
--					S_仕入伝票MF.仕入数量 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END,
--					S_仕入伝票MF.店舗仕入単価,
--					S_仕入伝票MF.店舗仕入金額 * CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -1 ELSE 1 END
--				FROM 
--					S_仕入伝票HF INNER JOIN S_仕入伝票MF 
--				    ON (S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD) 
--				  AND (S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号)
--				WHERE
--					S_仕入伝票HF.企業CD = @intKigyoCd
--				AND	S_仕入伝票HF.企業伝票番号 = @intDenpyo
--
--				IF @@error <> 0 GOTO Error_RollBack
--
--				SET @numIdx = @numIdx + 1
--				SET @numStart =  @numStart + 16
--
--			END
--		END
--	END
--
--
--	/* 企業名 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.企業名 = M_企業.企業名称
--	FROM
--		M_企業
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時  = @varSysDate
--	and WS_仕入明細書.企業CD=M_企業.企業CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	/* 店舗名 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.店舗名 = M_店舗.店舗名称
--	FROM
--		M_店舗
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時  = @varSysDate
--	and WS_仕入明細書.企業CD=M_店舗.企業CD	
--	and WS_仕入明細書.店舗CD=M_店舗.店舗CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	/* 仕入先名 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.仕入先名 = M_仕入先.仕入先名称
--	FROM
--		M_仕入先
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時  = @varSysDate
--	and WS_仕入明細書.仕入先CD=M_仕入先.仕入先CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	/* 仕入先営業所名 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.営業所名 = M_仕入先営業所.営業所名称
--	FROM
--		M_仕入先営業所
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時  = @varSysDate
--	and WS_仕入明細書.仕入先CD=M_仕入先営業所.仕入先CD
--	and WS_仕入明細書.営業所CD=M_仕入先営業所.営業所CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	/* 企業食材名・業者食材名・規格・発注入数・発注単位 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.企業食材名 = VM_企業店舗食材.企業食材名称,
--		WS_仕入明細書.規格 = (CASE WHEN WS_仕入明細書.仕入日 >= VM_企業店舗食材.新仕入先開始日 
--						THEN VM_企業店舗食材.新規格 
--						ELSE VM_企業店舗食材.規格 END),
--		WS_仕入明細書.入数 = (CASE WHEN WS_仕入明細書.仕入日 >= VM_企業店舗食材.新仕入先開始日 
--						THEN VM_企業店舗食材.新発注入数 
--						ELSE VM_企業店舗食材.発注入数 END),
--		WS_仕入明細書.発注単位 = (CASE WHEN WS_仕入明細書.仕入日 >= VM_企業店舗食材.新仕入先開始日 
--						THEN VM_企業店舗食材.新発注単位 
--						ELSE VM_企業店舗食材.発注単位 END)
--	FROM
--		VM_企業店舗食材
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時    = @varSysDate
--	and WS_仕入明細書.企業CD=VM_企業店舗食材.企業CD
--	and WS_仕入明細書.企業食材CD=VM_企業店舗食材.企業食材CD
--	and WS_仕入明細書.店舗CD=VM_企業店舗食材.店舗CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	
--	/* 単位名 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.発注単位 = M_単位.単位名称
--	FROM
--		M_単位
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時   = @varSysDate
--	and WS_仕入明細書.発注単位   = M_単位.単位CD
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--	/* 精算仕入日・仕入日 */
--	UPDATE
--		WS_仕入明細書
--	SET
--		WS_仕入明細書.精算仕入日 = REPLACE(WS_仕入明細書.精算仕入日,'/','') + left(datename(weekday,WS_仕入明細書.精算仕入日),1),
--		WS_仕入明細書.仕入日 = REPLACE(WS_仕入明細書.仕入日,'/','') + left(datename(weekday,WS_仕入明細書.仕入日),1)
--	WHERE
--		WS_仕入明細書.SESSIONID = @varSessionID
--	and	WS_仕入明細書.作成日時   = @varSysDate
--
--	IF @@error <> 0 GOTO Error_RollBack
--
--
--
--
--
--	COMMIT TRANSACTION		/* コミット */
--	RETURN 0
--
--/* エラー時処理 */
--Error_RollBack:
--	ROLLBACK TRANSACTION	/* ロールバック */
--
--
--
--
--GO
--SET QUOTED_IDENTIFIER OFF 
--GO
--SET ANSI_NULLS ON 
--GO
--
