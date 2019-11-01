if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[手動実行_食材マスタ削除対象抽出]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[手動実行_食材マスタ削除対象抽出]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE 手動実行_食材マスタ削除対象抽出
	 @intKigyoCd	int		-- 企業CD
AS
BEGIN

/************************************************************************
 *  オブジェクト: ストアドプロシージャ
 *  関数名      : dbo.手動実行_食材マスタ削除対象抽出
 *  機能概要    : 食材マスタから削除する対象データを抽出するプロシージャ
 *  引数        : intKigyoCd        : 企業CD
 *  戻値        : 成否
 *  備考        : 半製品は削除対象外とする
 *              : ﾚｼﾋﾟ関連の登録がある食材、食の安心関連の登録がある食材は削除対象外とする
 *				: ※[M_企業食材]と[M_業者企業食材]で同じ企業食材CDを設定している事が前提となるので設定が違う場合は考慮が必要
 *  更新履歴    : Rev 17.8.2   新規作成 by 松尾
 *              : Rev 17.11.8  M_企業食材で削除対象となったものはM_業者企業食材からも削除するよう修正 by 森川
 *              : Rev 17.12.8  実績を参照する範囲とマスタ更新を参照する範囲を分けて設定できるよう変更 by 森川
 ************************************************************************/

	/* 定数 */
	DECLARE @intKigyoPeriod int = 24	-- 過去 @intKigyoPeriod ヵ月の間に実績データの登録が無ければ削除対象とする
	DECLARE @intGyoshaPeriod int = 24	-- 取引終了日から @intGyoshaPeriod ヵ月経過していれば削除対象とする
	DECLARE @intMasterPeriod int = 17	-- 最終マスタ更新から@intMasterPeriod ヵ月経過していなければ削除対象外とする

	/* 企業食材削除対象 */
	DELETE FROM [作業_企業食材削除対象]
		WHERE [企業CD] = @intKigyoCd

	--①指定期間実績のないデータを抽出（マスタの更新日付も加味して取得）
	INSERT INTO [作業_企業食材削除対象]
		SELECT  [企業CD], [企業食材CD]
		FROM  [M_企業食材]
	WHERE [M_企業食材].[企業CD] = @intKigyoCd
	  AND [M_企業食材].[半製品区分] = 0
	  AND [M_企業食材].[更新日付] < CONVERT(varchar, DATEADD(month, -@intMasterPeriod, GETDATE()), 111) + ' 00:00:00'
	  AND NOT EXISTS
		(SELECT *
		 FROM  [H_発注F]
		 WHERE [M_企業食材].[企業CD] = [H_発注F].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [H_発注F].[企業食材CD]
		   AND [H_発注F].[発注日] > CONVERT(varchar, DATEADD(month, -@intKigyoPeriod, GETDATE()), 111))
	  AND NOT EXISTS
		(SELECT *
		 FROM  [S_仕入伝票MF]
		 INNER JOIN [S_仕入伝票HF] ON [S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
								  AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
		 WHERE [M_企業食材].[企業CD] = [S_仕入伝票MF].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [S_仕入伝票MF].[企業食材CD]
		   AND [S_仕入伝票HF].[仕入日] > CONVERT(varchar, DATEADD(month, -@intKigyoPeriod, GETDATE()), 111))
	  AND NOT EXISTS
		(SELECT *
		 FROM  [G_棚卸F]
		 WHERE [M_企業食材].[企業CD] = [G_棚卸F].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [G_棚卸F].[企業食材CD]
		   AND [G_棚卸F].[年月日] > CONVERT(varchar, DATEADD(month, -@intKigyoPeriod, GETDATE()), 111))
	 --諸口企業食材に設定されている食材は削除対象外
	 AND NOT EXISTS
		(SELECT *
		 FROM [M_企業仕入先]
		 WHERE [M_企業食材].[企業CD] = [M_企業仕入先].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [M_企業仕入先].[諸口企業食材CD])
	  
	--G_出庫Fに実績がある食材を対象外にする（G_出庫Fの件数が多い企業の場合SQLに時間がかかるためSQLを分割）
	DELETE FROM [作業_企業食材削除対象]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT *
		 FROM  [G_出庫F]
		 WHERE [作業_企業食材削除対象].[企業CD] = [G_出庫F].[企業CD]
		   AND [作業_企業食材削除対象].[企業食材CD] = [G_出庫F].[企業食材CD]
		   AND [G_出庫F].[出庫日] > CONVERT(varchar, DATEADD(month, -@intKigyoPeriod, GETDATE()), 111))

	--②削除対象外の設定
	--ﾚｼﾋﾟの登録がある食材は削除対象外にする
	DELETE FROM [作業_企業食材削除対象]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_ﾚｼﾋﾟ]
		 WHERE [作業_企業食材削除対象].[企業CD] = [M_ﾚｼﾋﾟ].[企業CD]
		   AND [作業_企業食材削除対象].[企業食材CD] = [M_ﾚｼﾋﾟ].[食材CD])

	DELETE FROM [作業_企業食材削除対象]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_店舗ﾚｼﾋﾟ]
		 WHERE [作業_企業食材削除対象].[企業CD] = [M_店舗ﾚｼﾋﾟ].[企業CD]
		   AND [作業_企業食材削除対象].[企業食材CD] = [M_店舗ﾚｼﾋﾟ].[食材CD])		
	
	--食の安心関連の登録がある食材は削除対象外にする
	DELETE [作業_企業食材削除対象]
	  FROM [作業_企業食材削除対象]
	  LEFT JOIN [M_業者企業食材]
		ON [M_業者企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		AND [M_業者企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS 
		(SELECT * 
		 FROM [M_FDB商品関連]
			WHERE [M_FDB商品関連].[企業CD] =  @intKigyoCd
			  AND [M_FDB商品関連].[企業CD] =  [M_業者企業食材].[企業CD]
			  AND [M_FDB商品関連].[業者CD] =  [M_業者企業食材].[業者CD]
			  AND [M_FDB商品関連].[業者食材CD] =  [M_業者企業食材].[業者食材CD]
		) 

	DELETE [作業_企業食材削除対象]
	  FROM [作業_企業食材削除対象]
	  LEFT JOIN [M_業者企業食材]
		ON [M_業者企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		AND [M_業者企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS 
		(SELECT * 
		 FROM [M_FDB商品関連_企業]
			WHERE [M_FDB商品関連_企業].[企業CD] =  @intKigyoCd
			  AND [M_FDB商品関連_企業].[企業CD] =  [M_業者企業食材].[企業CD]
			  AND [M_FDB商品関連_企業].[業者CD] =  [M_業者企業食材].[業者CD]
			  AND [M_FDB商品関連_企業].[業者食材CD] =  [M_業者企業食材].[業者食材CD]
		) 

	DELETE FROM [作業_企業食材削除対象]
	  WHERE [作業_企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_ｶﾛﾘｰ]
		 WHERE [作業_企業食材削除対象].[企業CD] = [M_ｶﾛﾘｰ].[企業CD]
		   AND [作業_企業食材削除対象].[企業食材CD] = [M_ｶﾛﾘｰ].[企業食材CD])


	/* 業者企業食材削除対象 */
	DELETE FROM [作業_業者企業食材削除対象]
		WHERE [企業CD] = @intKigyoCd

	--①取扱終了日から指定期間過ぎた食材を抽出（マスタの更新日付も加味して取得）
	INSERT INTO [作業_業者企業食材削除対象]
		SELECT  [食材ID], [業者CD], [業者食材CD], [企業CD], [企業食材CD]
		FROM  [M_業者企業食材]
		WHERE [M_業者企業食材].[企業CD] = @intKigyoCd
		  AND [M_業者企業食材].[取扱終了日] < CONVERT(varchar, DATEADD(month, -@intGyoshaPeriod, CONVERT(date,GetDate())), 111)
		  AND CASE WHEN [M_業者企業食材].[修正日付] IS NULL
				THEN [M_業者企業食材].[登録日付]
				ELSE [M_業者企業食材].[修正日付]
			  END < [M_業者企業食材].[取扱終了日]
		  AND CASE WHEN [M_業者企業食材].[修正日付] IS NULL
				THEN [M_業者企業食材].[登録日付]
				ELSE [M_業者企業食材].[修正日付]
			  END < CONVERT(varchar, DATEADD(month, -@intMasterPeriod, GETDATE()), 111) + ' 00:00:00'
		  AND [M_業者企業食材].[企業反映日付] < CONVERT(varchar, DATEADD(month, -@intMasterPeriod, GETDATE()), 111) + ' 00:00:00'
		  --企業食材の紐づけがあり、現時点で設定が終了していない食材は削除対象外
		  AND NOT EXISTS
			 (SELECT *
			  FROM [M_食材企業単価一覧]
			  WHERE [企業CD] = [M_業者企業食材].[企業CD]
			    AND [食材ID] = [M_業者企業食材].[食材ID]
			    AND [終了日] >= CONVERT(varchar,GETDATE(), 111))
		  AND NOT EXISTS
			 (SELECT *
			  FROM [M_食材地区単価一覧]
			  WHERE [企業CD] = [M_業者企業食材].[企業CD]
			    AND [食材ID] = [M_業者企業食材].[食材ID]
			    AND [終了日] >= CONVERT(varchar,GETDATE(), 111))
		  AND NOT EXISTS
			 (SELECT *
			  FROM [M_食材店舗単価一覧]
			  WHERE [企業CD] = [M_業者企業食材].[企業CD]
			    AND [食材ID] = [M_業者企業食材].[食材ID]
			    AND [終了日] >= CONVERT(varchar,GETDATE(), 111))

	--②削除対象となった企業食材に対応する食材を抽出（①で抽出済みのものは除く）
	INSERT INTO [作業_業者企業食材削除対象]
		SELECT  [食材ID], [業者CD], [業者食材CD], [企業CD], [企業食材CD]
		FROM  [M_業者企業食材]
		WHERE [M_業者企業食材].[企業CD] = @intKigyoCd
		AND EXISTS ( 
			SELECT *
			FROM [作業_企業食材削除対象]
			WHERE [作業_企業食材削除対象].[企業CD] = [M_業者企業食材].[企業CD]
			AND [作業_企業食材削除対象].[企業食材CD] = [M_業者企業食材].[企業食材CD]
		)
		AND NOT EXISTS (
			SELECT *
			FROM [作業_業者企業食材削除対象] AS TMP
			WHERE TMP.[食材ID] = [M_業者企業食材].[食材ID]
		)

	--③削除対象外の設定
	--ﾚｼﾋﾟの登録がある食材は削除対象外にする
	DELETE FROM [作業_業者企業食材削除対象]
	  WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_ﾚｼﾋﾟ]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = [M_ﾚｼﾋﾟ].[企業CD]
		   AND [作業_業者企業食材削除対象].[企業食材CD] = [M_ﾚｼﾋﾟ].[食材CD])

	DELETE FROM [作業_業者企業食材削除対象]
	  WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_店舗ﾚｼﾋﾟ]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = [M_店舗ﾚｼﾋﾟ].[企業CD]
		   AND [作業_業者企業食材削除対象].[企業食材CD] = [M_店舗ﾚｼﾋﾟ].[食材CD])	

	--食の安心関連の登録がある食材は削除対象外にする
	DELETE FROM [作業_業者企業食材削除対象]
	  WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
	    AND EXISTS (
			SELECT * 
			FROM [M_FDB商品関連]
			WHERE [M_FDB商品関連].[企業CD] =  @intKigyoCd
			  AND [M_FDB商品関連].[企業CD] =  [作業_業者企業食材削除対象].[企業CD]
			  AND [M_FDB商品関連].[業者CD] =  [作業_業者企業食材削除対象].[業者CD]
			  AND [M_FDB商品関連].[業者食材CD] =  [作業_業者企業食材削除対象].[業者食材CD]
		)

	DELETE FROM [作業_業者企業食材削除対象]
	  WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
	    AND EXISTS (
			SELECT * 
			FROM [M_FDB商品関連_企業]
			WHERE [M_FDB商品関連_企業].[企業CD] =  @intKigyoCd
			  AND [M_FDB商品関連_企業].[企業CD] =  [作業_業者企業食材削除対象].[企業CD]
			  AND [M_FDB商品関連_企業].[業者CD] =  [作業_業者企業食材削除対象].[業者CD]
			  AND [M_FDB商品関連_企業].[業者食材CD] =  [作業_業者企業食材削除対象].[業者食材CD]
		)

	DELETE FROM [作業_業者企業食材削除対象]
	  WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
	  AND EXISTS
		(SELECT * 
		 FROM [M_ｶﾛﾘｰ]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = [M_ｶﾛﾘｰ].[企業CD]
		   AND [作業_業者企業食材削除対象].[企業食材CD] = [M_ｶﾛﾘｰ].[企業食材CD]
		   AND [作業_業者企業食材削除対象].[業者食材CD] = [M_ｶﾛﾘｰ].[業者食材CD]
		   AND [作業_業者企業食材削除対象].[業者CD] = [M_ｶﾛﾘｰ].[業者CD])

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO