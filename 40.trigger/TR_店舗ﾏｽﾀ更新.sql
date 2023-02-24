SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_店舗ﾏｽﾀ更新
GO

CREATE  TRIGGER TR_店舗ﾏｽﾀ更新
ON 	M_店舗
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_店舗ﾏｽﾀ更新
■	機能概要	:	店舗変更時処理
■	備考		:
■	更新履歴	: 	2001/10/15   新規作成 by 山村
■				: 	Rev 15.6.12  レシピ展開データ削除対応  by tamura
■				: 	Rev 15.6.19  勤怠締の画面表示対応（店舗追加時に勤怠締データ登録） by 高木
■				: 	Rev 17.9.19  No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
■	        	:   Rev 18.10.24 No.17_001 勤怠大改修PJ_1次 by 力久
■	        	:   Rev 22.11.21 【保守対応】V2A9-406 勤怠締 エラー表示対応(help-7607) by 松尾
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @chkKigyo int
DECLARE @Tenpo int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @GyotaiOld int
DECLARE @GyotaiNew int

DECLARE @intKintaiUseKubun	int			/* 勤怠使用区分 */
DECLARE @delKigyo			int			/* 削除データの企業CD */
DECLARE @delTenpo			int			/* 削除データの店舗CD */
DECLARE @delFCKigyo			int			/* 削除データのFCｵｰﾅｰ企業CD */
DECLARE @insFCKigyo			int			/* 登録データのFCｵｰﾅｰ企業CD */
DECLARE @delGyotaiCode		int			/* 削除データの業態CD */
DECLARE @insGyotaiCode		int			/* 登録データの業態CD */
DECLARE @intCnt				int			/* 件数	*/	
DECLARE @varShimeYM_Syain	varchar(10)	/* 締年月度（社員） */
DECLARE @varShimeYM_PA		varchar(10)	/* 締年月度（ＰＡ） */


	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

	SET @Kigyo = Null
	SELECT @Kigyo = 企業CD,@Tenpo = 店舗CD FROM DELETED
	IF @Kigyo IS Null
		SELECT @Kigyo= 企業CD,@Tenpo = 店舗CD  FROM INSERTED

	SET @chkKigyo=Null
	SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @Tenpo

	IF @chkKigyo IS Null
		BEGIN
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@Tenpo,'TRIGGER',@varSysDate)
		END


/* ◆店舗の業態変更、店舗削除時 TMPレシピデータ削除 */
	
	SET @Kigyo = Null
	SET @Tenpo = Null
	SET @GyotaiOld = Null
	SET @GyotaiNew = Null
	
	SELECT @Kigyo= 企業CD,@Tenpo = 店舗CD,@GyotaiNew = 業態CD  FROM INSERTED
	IF @Tenpo IS NULL
	/* 店舗削除の場合 */
		BEGIN
			SELECT @Kigyo= 企業CD,@Tenpo = 店舗CD  FROM DELETED

			DELETE FROM TMP_レシピ展開_メニュー
			WHERE TMP_レシピ展開_メニュー.企業CD = @Kigyo AND TMP_レシピ展開_メニュー.店舗CD = @Tenpo
			
			DELETE FROM TMP_レシピ展開_半製品
			WHERE TMP_レシピ展開_半製品.企業CD = @Kigyo AND TMP_レシピ展開_半製品.店舗CD = @Tenpo
		END
	ELSE
		BEGIN
			SELECT @GyotaiOld = 業態CD  FROM DELETED
			
			IF @GyotaiOld IS NOT NULL
			/* 店舗更新の場合 */
				BEGIN
					IF @GyotaiNew <> @GyotaiOld
					/* 店舗の業態が変わった場合 */
						BEGIN
							/*メニューレシピ削除 */
							DELETE FROM メニューレシピ
							FROM TMP_レシピ展開_メニュー AS メニューレシピ
							INNER JOIN M_店舗
							ON  メニューレシピ.企業CD = M_店舗.企業CD
							AND メニューレシピ.店舗CD = M_店舗.店舗CD
							AND メニューレシピ.業態CD <> M_店舗.業態CD
							AND メニューレシピ.店舗CD <> 0
							WHERE メニューレシピ.企業CD = @Kigyo AND メニューレシピ.店舗CD = @Tenpo

							/* 半製品レシピ削除 */
							DELETE FROM 半製品レシピ
							FROM TMP_レシピ展開_半製品 AS 半製品レシピ
							INNER JOIN M_店舗
							ON  半製品レシピ.企業CD = M_店舗.企業CD
							AND 半製品レシピ.店舗CD = M_店舗.店舗CD
							AND 半製品レシピ.業態CD <> M_店舗.業態CD
							AND 半製品レシピ.店舗CD <> 0
							WHERE 半製品レシピ.企業CD = @Kigyo AND 半製品レシピ.店舗CD = @Tenpo
						END
				END
		END
	

/*=========================
	勤怠締データの作成
=========================*/
	
	SET @Kigyo = Null
	SET @Tenpo = Null
	SET @insFCKigyo = Null
	SET @insGyotaiCode = Null
	SET @delKigyo = Null
	SET @delTenpo = Null
	SET @delFCKigyo = Null
	SET @delGyotaiCode = Null

	SELECT @Kigyo = 企業CD, @Tenpo = 店舗CD, @insFCKigyo = FCｵｰﾅｰ企業CD, @insGyotaiCode = 業態CD FROM INSERTED
	SELECT @delKigyo = 企業CD, @delTenpo = 店舗CD, @delFCKigyo = FCｵｰﾅｰ企業CD, @delGyotaiCode = 業態CD FROM DELETED

	
	SET @intKintaiUseKubun = 1
	SELECT @intKintaiUseKubun = M_勤怠基本.勤怠使用区分
	FROM M_勤怠基本 WITH(NOLOCK)
	WHERE M_勤怠基本.企業CD = @Kigyo OR M_勤怠基本.企業CD = @delKigyo

	IF @Kigyo IS Null or @delKigyo IS NULL
		/* 【店舗の削除時、登録時】対象店舗の勤怠締データ削除 */
		BEGIN
			IF @intKintaiUseKubun = 1
				BEGIN
					DELETE FROM B_勤怠締F WHERE 企業CD = @delKigyo AND 店舗CD = @delTenpo
					DELETE FROM B_勤怠締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
				END
			ELSE
				BEGIN
					DELETE FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @delKigyo AND 店舗CD = @delTenpo
					DELETE FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
				END
		END
		
	IF @Kigyo IS NOT Null
		/* 【店舗の登録・更新時】対象店舗の勤怠締データ登録 */
		BEGIN
			SET @chkKigyo = Null
			IF @intKintaiUseKubun = 1
				BEGIN
					SELECT @chkKigyo = 企業CD FROM B_勤怠締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
				END
			ELSE
				BEGIN
					SELECT @chkKigyo = 企業CD FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
				END
	
			/* 新勤怠では直営/FCの切り替え時、データ不整合（締済なのに締集計Fが無いなど）を防ぐため、勤怠締データの登録は行わない（help-7607） */
			IF (@chkKigyo IS Null and (@intKintaiUseKubun = 1 or (@Kigyo IS NOT NULL and @delKigyo IS NULL))) or ( @chkKigyo IS NOT Null and @intKintaiUseKubun = 1 and @delFCKigyo <> @insFCKigyo )
				/* 店舗の新規登録時、FCｵｰﾅｰ企業CDが変更になる場合（直営店⇒FC店など）の更新時に対象店舗の勤怠締データ登録 */
				BEGIN
					IF @chkKigyo IS NOT Null and @delFCKigyo <> @insFCKigyo
						/* 更新時（対象店舗のFCｵｰﾅｰ企業設定が変わった場合）勤怠締データ削除 */
						BEGIN
							IF @intKintaiUseKubun = 1
							BEGIN
								DELETE FROM B_勤怠締F WHERE 企業CD = @delKigyo AND 店舗CD = @delTenpo
							END
						ELSE
							BEGIN
								DELETE FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @delKigyo AND 店舗CD = @delTenpo
							END
						END

					SET @chkKigyo = Null
					IF @intKintaiUseKubun = 1
						BEGIN
							SELECT @chkKigyo = 企業CD FROM B_勤怠締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
						END
					ELSE
						BEGIN
							SELECT @chkKigyo = 企業CD FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
						END

					IF @chkKigyo IS Null 
						/* 登録店舗、更新後店舗の勤怠締データがない場合 */
						BEGIN
							SET @intCnt = 0
							IF @intKintaiUseKubun = 1
								BEGIN
									SELECT @intCnt = COUNT(*) FROM B_勤怠締F WHERE 企業CD = @Kigyo
								END
							ELSE
								BEGIN
									SELECT @intCnt = COUNT(*) FROM aspit_kintai.dbo.B_勤怠実績締F WHERE 企業CD = @Kigyo
								END
	
							/* 企業の勤怠締データがなければデータ登録なし */
							IF @intCnt > 0
								BEGIN 
									SET @chkKigyo = Null
									SELECT @chkKigyo = 企業CD FROM M_店舗
										WHERE 企業CD = @Kigyo AND FCｵｰﾅｰ企業CD <> 0 AND 真FC区分 = 1
	
									IF @chkKigyo IS NOT Null
										/* FC店舗あり */
										BEGIN
											SET @chkKigyo = Null
											SELECT @chkKigyo = 企業CD FROM INSERTED
												WHERE 企業CD = @Kigyo AND FCｵｰﾅｰ企業CD <> 0 AND 真FC区分 = 1
	
											IF @chkKigyo IS NOT Null
												/* 登録店舗がFC店舗の場合 */
												BEGIN
													SET @chkKigyo = Null
													IF @intKintaiUseKubun = 1
														BEGIN
															SELECT DISTINCT @chkKigyo = B.企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA 
															FROM B_勤怠締F B
															INNER JOIN M_店舗 K ON B.企業CD = K.企業CD AND B.店舗CD = K.店舗CD
															WHERE B.企業CD = @Kigyo AND K.FCｵｰﾅｰ企業CD = @insFCKigyo
														END
													ELSE
														BEGIN
															SELECT DISTINCT @chkKigyo = B.企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA 
															FROM aspit_kintai.dbo.B_勤怠実績締F B
															INNER JOIN M_店舗 K ON B.企業CD = K.企業CD AND B.店舗CD = K.店舗CD
															WHERE B.企業CD = @Kigyo AND K.FCｵｰﾅｰ企業CD = @insFCKigyo
														END
	
													IF @chkKigyo IS NOT Null
														/* FC他店舗の締データがあれば、自店舗のデータ登録（他店舗の締データがなければ、企業の締データあり） */
														BEGIN
															IF @intKintaiUseKubun = 1
															BEGIN
																INSERT INTO B_勤怠締F 
																	(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CDPA, ﾕｰｻﾞID, 更新日付) 
																VALUES 
																	(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
															END
														ELSE
															BEGIN
																INSERT INTO aspit_kintai.dbo.B_勤怠実績締F 
																	(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CD_PA, ﾕｰｻﾞID, 更新日付) 
																VALUES 
																	(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
															END
														END
												END
											ELSE
												/* 登録店舗が直営店舗の場合 */
												BEGIN
													SET @chkKigyo = Null
													IF @intKintaiUseKubun = 1
														BEGIN
															SELECT @chkKigyo = B.企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA 
															FROM B_勤怠締F B
															INNER JOIN M_店舗 K ON B.企業CD = K.企業CD AND B.店舗CD = K.店舗CD
															WHERE B.企業CD = @Kigyo AND B.店舗CD > 0 AND NOT(K.FCｵｰﾅｰ企業CD <>0 AND 真FC区分 = 1)
														END
													ELSE
														BEGIN
															SELECT @chkKigyo = B.企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA 
															FROM aspit_kintai.dbo.B_勤怠実績締F B
															INNER JOIN M_店舗 K ON B.企業CD = K.企業CD AND B.店舗CD = K.店舗CD
															WHERE B.企業CD = @Kigyo AND B.店舗CD > 0 AND NOT(K.FCｵｰﾅｰ企業CD <>0 AND 真FC区分 = 1)
														END
	
													IF @chkKigyo IS NOT Null
														/* FC他店舗の締データがあれば、自店舗のデータ登録（他店舗の締データがなければ、企業の締データあり） */
														BEGIN
															IF @intKintaiUseKubun = 1
															BEGIN
																INSERT INTO B_勤怠締F 
																	(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CDPA, ﾕｰｻﾞID, 更新日付) 
																VALUES 
																	(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
															END
														ELSE
															BEGIN
																INSERT INTO aspit_kintai.dbo.B_勤怠実績締F 
																	(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CD_PA, ﾕｰｻﾞID, 更新日付) 
																VALUES 
																	(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
															END
														END
												END
										END
									ELSE
										/* 直営店舗のみ */
										BEGIN
											SET @chkKigyo = Null
											IF @intKintaiUseKubun = 1
												BEGIN
													SELECT @chkKigyo = 企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA FROM B_勤怠締F
													WHERE 企業CD = @Kigyo AND 店舗CD > 0
												END
											ELSE
												BEGIN
													SELECT @chkKigyo = 企業CD, @varShimeYM_Syain = 締年月度, @varShimeYM_PA = 締年月度PA FROM aspit_kintai.dbo.B_勤怠実績締F
													WHERE 企業CD = @Kigyo AND 店舗CD > 0
												END
	
											IF @chkKigyo IS NOT Null
												/* 他店舗の締データがあれば、自店舗のデータ登録（他店舗の締データがなければ、企業の締データあり） */
												BEGIN
													IF @intKintaiUseKubun = 1
													BEGIN
														INSERT INTO B_勤怠締F 
															(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CDPA, ﾕｰｻﾞID, 更新日付) 
														VALUES 
															(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
													END
												ELSE
													BEGIN
														INSERT INTO aspit_kintai.dbo.B_勤怠実績締F 
															(企業CD, 店舗CD, 締年月度, 締年月度PA, 処理中ﾌﾗｸﾞ, 処理中ﾌﾗｸﾞPA, 結果CD, 結果CD_PA, ﾕｰｻﾞID, 更新日付) 
														VALUES 
															(@Kigyo, @Tenpo, @varShimeYM_Syain, @varShimeYM_PA, 0, 0, 0, 0, 'TRIGGER', @varSysDate)
													END
												END
										END
								END
						END
				END
		END

/*=================================================
	食材検索時の中間テーブル生成フラグを立てる
=================================================*/

	SET @Kigyo = NULL
	SET @delKigyo = NULL

	SELECT @Kigyo = 企業CD FROM INSERTED
	SELECT @delKigyo = 企業CD FROM DELETED

	/* [M_店舗]削除時 */
	IF @Kigyo IS NULL AND @delKigyo IS NOT NULL
		BEGIN
			DELETE 
			FROM
			  M_食材中間テーブル生成管理 
			WHERE
			  EXISTS ( 
			    SELECT
			      * 
			    FROM
			      DELETED 
			    WHERE
			      DELETED.企業CD = M_食材中間テーブル生成管理.企業CD 
			      AND DELETED.店舗CD = M_食材中間テーブル生成管理.店舗CD
			  ) 
		END 

	/* [M_店舗]登録時 */
	IF @Kigyo IS NOT NULL AND @delKigyo IS NULL
		BEGIN
            INSERT INTO M_食材中間テーブル生成管理( 
              企業CD
              , 店舗CD
              , 生成ﾌﾗｸﾞ
              , ﾕｰｻﾞID
              , 更新日付
            ) 
            SELECT
              INSERTED.企業CD
              , INSERTED.店舗CD
              , 1
              , INSERTED.ﾕｰｻﾞID
              , INSERTED.更新日付
            FROM
              INSERTED
		END
	  
	/* [M_店舗]更新時 */
	IF @Kigyo IS NOT NULL AND @delKigyo IS NOT NULL
		BEGIN
			/* 中間テーブルに影響がある項目(企業CD,店舗CD以外)が更新された場合 */
			UPDATE M_食材中間テーブル生成管理 
			SET
			  生成ﾌﾗｸﾞ = 1
			  , ﾕｰｻﾞID = INSERTED.ﾕｰｻﾞID
			  , 更新日付 = INSERTED.更新日付
			FROM INSERTED
			WHERE
			  EXISTS ( 
				SELECT
				  * 
				FROM
				  DELETED,INSERTED 
				WHERE
				  INSERTED.企業CD = M_食材中間テーブル生成管理.企業CD 
				  AND INSERTED.店舗CD = M_食材中間テーブル生成管理.店舗CD
				  AND(
					DELETED.業態CD <> INSERTED.業態CD 
					OR DELETED.地区CD <> INSERTED.地区CD 
					OR DELETED.FC区分 <> INSERTED.FC区分
				  )
			  )

			/* 企業CD,店舗CDが更新された場合、更新前のデータを削除 */
			DELETE 
			FROM
			  M_食材中間テーブル生成管理 
			WHERE
			  EXISTS ( 
			    SELECT
			      * 
			    FROM
			      DELETED,INSERTED
			    WHERE
			      DELETED.企業CD = M_食材中間テーブル生成管理.企業CD 
			      AND DELETED.店舗CD = M_食材中間テーブル生成管理.店舗CD
				  AND(
					DELETED.企業CD <> INSERTED.企業CD 
					OR DELETED.店舗CD <> INSERTED.店舗CD
				  )
			  ) 

			/* 企業CD,店舗CDが更新された場合、更新後のデータを登録 */
            INSERT INTO M_食材中間テーブル生成管理( 
              企業CD
              , 店舗CD
              , 生成ﾌﾗｸﾞ
              , ﾕｰｻﾞID
              , 更新日付
            ) 
            SELECT
              INSERTED.企業CD
              , INSERTED.店舗CD
              , 1
              , INSERTED.ﾕｰｻﾞID
              , INSERTED.更新日付
            FROM
              INSERTED,DELETED
			WHERE
			  DELETED.企業CD <> INSERTED.企業CD 
			  OR DELETED.店舗CD <> INSERTED.店舗CD
		END	
	

    /* TMP_○○削除処理 */
    /* ※FCｵｰﾅｰ企業CDが変更されることにより、TMP_○○のレコードが変わる可能性があるため削除する※ */
	IF @insFCKigyo <> @delFCKigyo OR @insGyotaiCode <> @delGyotaiCode
    /* FCｵｰﾅｰ企業CDが変更されている場合、削除実行 */
		Begin
			DELETE FROM TMP_店舗別勤怠基本 WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo

			DELETE FROM TMP_日別店舗別単価時間設定 WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
					
			DELETE FROM TMP_店舗別変形労働ﾊﾟﾀｰﾝ WHERE 企業CD = @Kigyo AND 店舗CD = @Tenpo
		End


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
