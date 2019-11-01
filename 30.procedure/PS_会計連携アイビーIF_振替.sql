if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_会計連携アイビーIF_振替]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_会計連携アイビーIF_振替]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PS_会計連携アイビーIF_振替
	 @varTargetKikanFrom varchar(10)			/* 抽出期間From */
	,@varTargetKikanTo   varchar(10)			/* 抽出期間To */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PS_会計連携アイビーIF_振替
 *	機能概要	: アイビーSMILE連携の振替データ実行前のストアドプロシージャ
 *	引数		: varTargetKikanFrom    : 抽出期間From
 *				: varTargetKikanTo		: 抽出期間To
 *	戻値		: なし
 *	備考		: アイビー(企業CD:54121868)の振替連携パターン(パターンCD:51)に特化
 *	更新履歴	: Rev 15.9.16 新規作成 by 鈴木
 ************************************************************************/

	
	/********************************************************
		バッチ起動の場合、対象期間範囲の取得
	 ********************************************************/
	IF (@varTargetKikanFrom Is Null) OR (@varTargetKikanFrom = '') OR (@varTargetKikanFrom = 'Null')
	BEGIN
		--前回抽出日時を取得
		DECLARE @varLastChushutsuDateTime varchar(19)  /* 最終抽出日時 */
		SELECT @varLastChushutsuDateTime = ISNULL(MAX(L_会計連携DL履歴.処理開始日時),'')
		  FROM L_会計連携DL履歴
		 WHERE L_会計連携DL履歴.企業CD = 54121868
		   AND L_会計連携DL履歴.ﾊﾟﾀｰﾝCD = 51
		   AND L_会計連携DL履歴.処理結果区分 IN (8, 9)
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--対象抽出期間を取得
		SELECT @varTargetKikanFrom = LEFT(dbo.fn_GetGetsudoHanni2(MIN(G_在庫締管理F.締年月), M_企業.決算日, M_企業.月度ﾌﾗｸﾞ),10)
		     , @varTargetKikanTo = RIGHT(dbo.fn_GetGetsudoHanni2(MAX(G_在庫締管理F.締年月), M_企業.決算日, M_企業.月度ﾌﾗｸﾞ),10)
		  FROM G_在庫締管理F 
		 INNER JOIN M_企業 
		    ON M_企業.企業CD = G_在庫締管理F.企業CD 
		 WHERE G_在庫締管理F.企業CD = 54121868
		   AND G_在庫締管理F.更新日付  >= IsNull(@varLastChushutsuDateTime, '')
		   AND G_在庫締管理F.処理ｽﾃｰﾀｽ = 2 
		 GROUP BY
		       G_在庫締管理F.企業CD
		     , M_企業.決算日
		     , M_企業.月度ﾌﾗｸﾞ
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--対象が存在しない場合は処理終了
		IF @varTargetKikanFrom Is Null
			RETURN 0

	END


	/********************************************************
	    ワークテーブルの既存データを削除
	 ********************************************************/
	DELETE
	  FROM WS_会計連携アイビーIF_振替
	 WHERE 企業CD = 54121868
	   AND 振替日 >= @varTargetKikanFrom
	   AND 振替日 <= @varTargetKikanTo
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return


	/********************************************************
	    ワークテーブルに対象データを登録
	 ********************************************************/
	--履歴データを登録
	INSERT INTO WS_会計連携アイビーIF_振替
	     ( SESSIONID
	     , 作成日時
	     , 振替ID
	     , 企業CD
	     , 振替元店舗CD
	     , 振替元部門CD
	     , 振替先店舗CD
	     , 振替先部門CD
	     , 振替日
	     , 企業食材CD
	     , 振替金額
	     , 商品CD用部門CD1
	     , 商品CD用部門CD2
	     , 直接間接区分
	     )
	SELECT 'PROCEDURE'
	     , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	     , ID
	     , 企業CD
	     , 振替元店舗CD
	     , 振替元部門CD
	     , 振替先店舗CD
	     , 振替先部門CD
	     , 振替日
	     , 企業食材CD
	     , 振替金額
	     , 商品CD用部門CD1
	     , 商品CD用部門CD2
	     , 直接間接区分
	  FROM (--▼▼▼ 店舗間移動分 ▼▼▼
	        SELECT G_振替F.ID
	             , G_振替F.企業CD
	             , G_振替F.振替元店舗CD
	             , G_振替F.振替元部門CD
	             , G_振替F.振替先店舗CD
	             , G_振替F.振替先部門CD
	             , G_振替F.振替日
	             , G_振替F.企業食材CD
	             , G_振替F.振替金額
	             , G_振替F.振替元部門CD AS 商品CD用部門CD1
	             , G_振替F.振替先部門CD AS 商品CD用部門CD2
	             , '' AS 直接間接区分
	             , G_振替F.振替伝票番号
	          FROM G_振替F
	          LEFT JOIN M_科目 AS TBL_先科目
	            ON TBL_先科目.企業CD = G_振替F.企業CD
	           AND TBL_先科目.科目CD = G_振替F.科目CD
	         WHERE G_振替F.企業CD = 54121868
	           AND G_振替F.振替日 >= @varTargetKikanFrom
	           AND G_振替F.振替日 <= @varTargetKikanTo
	           AND NOT EXISTS (SELECT 'X'
	                             FROM M_店舗
	                            WHERE M_店舗.企業CD = G_振替F.企業CD
	                              AND M_店舗.店舗CD = G_振替F.振替元店舗CD
	                              AND M_店舗.店舗区分 = 2)
	           AND NOT EXISTS (SELECT 'X'
	                             FROM M_店舗
	                            WHERE M_店舗.企業CD = G_振替F.企業CD
	                              AND M_店舗.店舗CD = G_振替F.振替先店舗CD
	                              AND M_店舗.店舗区分 = 2)
	           AND TBL_先科目.経費区分 <> 1

	        --▼▼▼ CK移動の間接費分 ▼▼▼
	         UNION ALL
	        SELECT G_振替F.ID
	             , G_振替F.企業CD
	             , G_振替F.振替元店舗CD
	             , G_振替F.振替元部門CD
	             , G_振替F.振替先店舗CD
	             , G_振替F.振替先部門CD
	             , G_振替F.振替日
	             , G_振替F.企業食材CD
	             , ROUND(CASE WHEN M_企業食材.新振替単価開始日 <= G_振替F.振替日
	                          THEN CASE M_企業食材.新振替単価適用区分
	                                    WHEN 0 THEN (G_振替F.振替金額/(100+M_企業食材.新振替単価)) * M_企業食材.新振替単価
	                                    WHEN 1 THEN M_企業食材.新振替単価 * G_振替F.振替数量
	                                    ELSE (M_企業食材.新振替単価
	                                            - (CASE WHEN M_企業食材.半製品区分 = 0
	                                                    THEN CASE WHEN WK_食材.新単価開始日      <= G_振替F.振替日 THEN WK_食材.店舗新売価    ELSE WK_食材.店舗旧売価 END
	                                                    ELSE CASE WHEN M_企業食材.新半製品開始日 <= G_振替F.振替日 THEN M_企業食材.半製品原価 ELSE M_企業食材.新半製品原価 END
	                                                END)
	                                            ) * G_振替F.振替数量
	                                END 
	                          ELSE CASE M_企業食材.振替単価適用区分
	                                    WHEN 0 THEN (G_振替F.振替金額/(100+M_企業食材.振替単価)) * M_企業食材.振替単価
	                                    WHEN 1 THEN M_企業食材.振替単価 * G_振替F.振替数量
	                                    ELSE (M_企業食材.振替単価
	                                           - (CASE WHEN M_企業食材.半製品区分 = 0
	                                                   THEN CASE WHEN WK_食材.新単価開始日      <= G_振替F.振替日 THEN WK_食材.店舗新売価    ELSE WK_食材.店舗旧売価 END
	                                                   ELSE CASE WHEN M_企業食材.新半製品開始日 <= G_振替F.振替日 THEN M_企業食材.半製品原価 ELSE M_企業食材.新半製品原価 END
	                                               END)
	                                         ) * G_振替F.振替数量
	                                END 
	                     END ,0) AS 振替金額
	             , CASE WHEN M_振替元店舗.店舗区分 = 2
	                    THEN G_振替F.振替先部門CD
	                    ELSE G_振替F.振替元部門CD
	                END AS 商品CD用部門CD1
	             , CASE WHEN M_振替先店舗.店舗区分 = 2
	                    THEN G_振替F.振替元部門CD
	                    ELSE G_振替F.振替先部門CD
	                END AS 商品CD用部門CD2
	             , '_2' AS 直接間接区分
	             , G_振替F.振替伝票番号
	          FROM G_振替F
	          LEFT JOIN M_店舗 M_振替元店舗
	            ON M_振替元店舗.企業CD = G_振替F.企業CD
	           AND M_振替元店舗.店舗CD = G_振替F.振替元店舗CD
	          LEFT JOIN M_店舗 M_振替先店舗
	            ON M_振替先店舗.企業CD = G_振替F.企業CD
	           AND M_振替先店舗.店舗CD = G_振替F.振替先店舗CD
	          LEFT JOIN M_企業食材
	            ON M_企業食材.企業CD     = G_振替F.企業CD
	           AND M_企業食材.企業食材CD = G_振替F.企業食材CD
	          LEFT JOIN VM_店舗使用食材一覧 WK_食材
	            ON WK_食材.企業CD     = G_振替F.企業CD
	           AND WK_食材.店舗CD     = G_振替F.振替元店舗CD
	           AND WK_食材.企業食材CD = G_振替F.企業食材CD
	           AND WK_食材.開始日    <= G_振替F.振替日
	           AND WK_食材.終了日     > G_振替F.振替日
	           AND M_企業食材.半製品区分  = 0
	          LEFT JOIN M_科目 AS TBL_先科目
	            ON TBL_先科目.企業CD = G_振替F.企業CD
	           AND TBL_先科目.科目CD = G_振替F.科目CD
	         WHERE G_振替F.企業CD = 54121868
	           AND G_振替F.振替日 >= @varTargetKikanFrom
	           AND G_振替F.振替日 <= @varTargetKikanTo
	           AND (   IsNull(M_企業食材.配送部門CD, 0) <> 0
	                OR IsNull(M_企業食材.配送区分, 0) <> 0)
	           AND (   M_振替元店舗.店舗区分 = 2
	                OR M_振替先店舗.店舗区分 = 2)
	           AND TBL_先科目.経費区分 <> 1

	        --▼▼▼ CK移動の直接費分 ▼▼▼
	         UNION ALL
	        SELECT G_振替F.ID
	             , G_振替F.企業CD
	             , G_振替F.振替元店舗CD
	             , G_振替F.振替元部門CD
	             , G_振替F.振替先店舗CD
	             , G_振替F.振替先部門CD
	             , G_振替F.振替日
	             , G_振替F.企業食材CD
	             , CASE WHEN (IsNull(M_企業食材.配送部門CD, 0) = 0 AND IsNull(M_企業食材.配送区分, 0) = 0)
	                     THEN G_振替F.振替金額
	                     ELSE G_振替F.振替金額 - ROUND(CASE WHEN M_企業食材.新振替単価開始日 <= G_振替F.振替日
	                                                        THEN CASE M_企業食材.新振替単価適用区分
	                                                                  WHEN 0 THEN (G_振替F.振替金額/(100+M_企業食材.新振替単価)) * M_企業食材.新振替単価
	                                                                  WHEN 1 THEN M_企業食材.新振替単価 * G_振替F.振替数量
	                                                                  ELSE (M_企業食材.新振替単価
	                                                                          - (CASE WHEN M_企業食材.半製品区分 = 0
	                                                                                  THEN CASE WHEN WK_食材.新単価開始日      <= G_振替F.振替日 THEN WK_食材.店舗新売価    ELSE WK_食材.店舗旧売価 END
	                                                                                  ELSE CASE WHEN M_企業食材.新半製品開始日 <= G_振替F.振替日 THEN M_企業食材.半製品原価 ELSE M_企業食材.新半製品原価 END
	                                                                              END)
	                                                                       ) * G_振替F.振替数量
	                                                              END 
	                                                        ELSE CASE M_企業食材.振替単価適用区分
	                                                                  WHEN 0 THEN (G_振替F.振替金額/(100+M_企業食材.振替単価)) * M_企業食材.振替単価
	                                                                  WHEN 1 THEN M_企業食材.振替単価 * G_振替F.振替数量
	                                                                  ELSE (M_企業食材.振替単価
	                                                                         - (CASE WHEN M_企業食材.半製品区分 = 0
	                                                                                 THEN CASE WHEN WK_食材.新単価開始日      <= G_振替F.振替日 THEN WK_食材.店舗新売価    ELSE WK_食材.店舗旧売価 END
	                                                                                 ELSE CASE WHEN M_企業食材.新半製品開始日 <= G_振替F.振替日 THEN M_企業食材.半製品原価 ELSE M_企業食材.新半製品原価 END
	                                                                             END)
	                                                                        ) * G_振替F.振替数量
	                                                              END 
	                                                    END ,0) END AS 振替金額
	             , CASE WHEN M_振替元店舗.店舗区分 = 2
	                    THEN G_振替F.振替先部門CD
	                    ELSE G_振替F.振替元部門CD
	                 END AS 商品CD用部門CD1
	             , CASE WHEN M_振替先店舗.店舗区分 = 2
	                    THEN G_振替F.振替元部門CD
	                    ELSE G_振替F.振替先部門CD
	                 END AS 商品CD用部門CD2
	             , '_1' AS 直接間接区分
	             , G_振替F.振替伝票番号
	          FROM G_振替F
	          LEFT JOIN S_振替伝票HF
	            ON S_振替伝票HF.企業CD = G_振替F.企業CD
	           AND S_振替伝票HF.振替伝票番号 = G_振替F.振替伝票番号
	          LEFT JOIN M_店舗 M_振替元店舗
	            ON M_振替元店舗.企業CD = G_振替F.企業CD
	           AND M_振替元店舗.店舗CD = G_振替F.振替元店舗CD
	          LEFT JOIN M_店舗 M_振替先店舗
	            ON M_振替先店舗.企業CD = G_振替F.企業CD
	           AND M_振替先店舗.店舗CD = G_振替F.振替先店舗CD
	          LEFT JOIN M_企業食材
	            ON M_企業食材.企業CD     = G_振替F.企業CD
	           AND M_企業食材.企業食材CD = G_振替F.企業食材CD
	          LEFT JOIN VM_店舗使用食材一覧 WK_食材
	            ON WK_食材.企業CD     = G_振替F.企業CD
	           AND WK_食材.店舗CD     = G_振替F.振替元店舗CD
	           AND WK_食材.企業食材CD = G_振替F.企業食材CD
	           AND WK_食材.開始日    <= G_振替F.振替日
	           AND WK_食材.終了日     > G_振替F.振替日
	           AND M_企業食材.半製品区分  = 0
	          LEFT JOIN M_科目 AS TBL_先科目
	            ON TBL_先科目.企業CD = G_振替F.企業CD
	           AND TBL_先科目.科目CD = G_振替F.科目CD
	         WHERE G_振替F.企業CD = 54121868
	           AND G_振替F.振替日 >= @varTargetKikanFrom
	           AND G_振替F.振替日 <= @varTargetKikanTo
	           AND (   M_振替元店舗.店舗区分 = 2
	                OR M_振替先店舗.店舗区分 = 2)
	           AND TBL_先科目.経費区分 <> 1
	     
	       ) WK_振替F
	 WHERE NOT EXISTS (SELECT *
	                    FROM WS_会計連携アイビーIF_振替
	                   WHERE WS_会計連携アイビーIF_振替.振替ID = WK_振替F.ID)
	   AND NOT EXISTS (SELECT *
	                    FROM VS_会計連携アイビーIF_他勘定
	                   WHERE VS_会計連携アイビーIF_他勘定.企業CD = 54121868
	                     AND VS_会計連携アイビーIF_他勘定.振替伝票番号 = WK_振替F.振替伝票番号)
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return


	--正常終了
	RETURN 0

/* エラー時処理 */
Error_Return:
	RETURN 99
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
