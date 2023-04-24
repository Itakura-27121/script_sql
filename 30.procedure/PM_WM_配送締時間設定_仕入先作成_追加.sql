IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PM_WM_配送締時間設定_仕入先作成_追加]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PM_WM_配送締時間設定_仕入先作成_追加]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PM_WM_配送締時間設定_仕入先作成_追加]
     @varCreateDateTime varchar(26)
    ,@varAspitID        nvarchar(60)
    ,@numShiiresakiCode numeric(8, 0)
	,@numKigyoCode numeric(8, 0)         = 0
	,@numEigyoshoCode numeric(5, 0)      = 99999
	,@numTenpoCode numeric(4, 0)         = 0
	,@numHaisouPatternCode numeric(5, 0) = 99999
AS
/************************************************************************
 *  オブジェクト: [PM_WM_配送締時間設定_仕入先作成_追加]
 *  機能概要    : [WM_配送締時間設定_仕入先]に追加配送データを登録する
 *  引数        : @varCreateDateTime    : 作成日時
 *              : @varAspitID           : AspitID
 *              : @numShiiresakiCode    : 仕入先CD
 *              : @numKigyoCode         : 企業CD（省略可）
 *              : @numEigyoshoCode      : 営業所CD（省略可）
 *              : @numTenpoCode         : 店舗CD（省略可）
 *              : @numHaisouPatternCode : 配送ﾊﾟﾀｰﾝCD（省略可）
 *  備考        : 作成したワークは利用が終わったら各機能側にて削除すること
 *  更新履歴    : Rev 23.4.19 V2A9-339 配送締時間設定（臨時）へのアラート機能追加(s-1150) 新規作成 by 松尾
 ************************************************************************/
BEGIN
    --事前削除
	DELETE FROM [WM_配送締時間設定_仕入先]
	 WHERE [作成日時] = @varCreateDateTime
	   AND [AspitID]  = @varAspitID

	/***************************************************
	■UPDATEをかけていくためのベースを登録■
	***************************************************/

	INSERT INTO [WM_配送締時間設定_仕入先]
		 ( [作成日時]
		  ,[AspitID]
		  ,[仕入先CD]
		  ,[企業CD]
		  ,[営業所CD]
		  ,[店舗CD]
		  ,[配送ﾊﾟﾀｰﾝCD]
		  ,[納品日]
		  ,[納品曜日]
		  ,[発注日]
		  ,[発注曜日]
		  ,[リードタイム]
		  ,[発注締時間]
		  ,[設定存在フラグ]
		 )
	SELECT DISTINCT @varCreateDateTime AS 作成日時
				   ,@varAspitID AS AspitID
				   ,[M_企業仕入先].[仕入先CD]
				   ,[M_企業仕入先].[企業CD]
				   ,ISNULL([M_仕入先営業所設定].[営業所CD], 0) AS 営業所CD
				   ,[M_店舗].[店舗CD]
				   ,WK_配送ﾊﾟﾀｰﾝ.[配送ﾊﾟﾀｰﾝCD]
				   ,WK_納品日.[納品日]
				   ,CASE WHEN WK_納品日.[納品日] = '9999/99/99'
						 THEN WK_曜日.曜日CD
						 ELSE DATEPART(WEEKDAY, CONVERT(DATE, WK_納品日.[納品日]))
					END AS 納品曜日
				   ,'' AS 発注日
				   ,0 AS 発注曜日
				   ,0 AS リードタイム
				   ,'' AS 発注締時間
				   ,0 AS 設定存在フラグ
	  FROM [M_企業仕入先] WITH(NOLOCK)
	 INNER JOIN [M_店舗] WITH(NOLOCK)
		ON [M_店舗].[企業CD] = [M_企業仕入先].[企業CD]
	  LEFT JOIN [M_仕入先営業所設定] WITH(NOLOCK)
		ON [M_仕入先営業所設定].[仕入先CD] = [M_企業仕入先].[仕入先CD]
	   AND [M_仕入先営業所設定].[企業CD]   = [M_企業仕入先].[企業CD]
	   AND [M_仕入先営業所設定].[店舗CD]   = [M_店舗].[店舗CD]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
				   FROM [M_仕入先配送ﾊﾟﾀｰﾝ] WITH(NOLOCK)
				  UNION ALL
				 SELECT 0 AS 企業CD
					   ,0 AS 仕入先CD
					   ,0 AS 配送ﾊﾟﾀｰﾝCD
				) AS WK_配送ﾊﾟﾀｰﾝ
		ON (    [WK_配送ﾊﾟﾀｰﾝ].[企業CD] = [M_企業仕入先].[企業CD]
			AND ([WK_配送ﾊﾟﾀｰﾝ].[仕入先CD] = [M_企業仕入先].[仕入先CD])
		   )
		OR (    [WK_配送ﾊﾟﾀｰﾝ].[企業CD] = 0
			AND ([WK_配送ﾊﾟﾀｰﾝ].[仕入先CD] = 0)
		   )
	 INNER JOIN (SELECT DISTINCT [仕入先CD]
								,[納品日]
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [発注日]   >= CASE WHEN FORMAT(GETDATE(), 'HH:mm:ss') BETWEEN '00:00:00' AND '04:00:00'
										   THEN FORMAT(DATEADD(DAY, -1, GETDATE()), 'yyyy/MM/dd')
										   ELSE FORMAT(GETDATE(), 'yyyy/MM/dd')
									  END
				  UNION ALL
				 SELECT 0 AS 仕入先CD
					   ,'9999/99/99' AS 納品日
				) AS WK_納品日
		ON WK_納品日.[仕入先CD] = [M_企業仕入先].[仕入先CD]
		OR WK_納品日.[仕入先CD] = 0
	 CROSS JOIN (SELECT 1 AS 曜日CD UNION ALL SELECT 2 AS 曜日CD UNION ALL SELECT 3 AS 曜日CD UNION ALL
				 SELECT 4 AS 曜日CD UNION ALL SELECT 5 AS 曜日CD UNION ALL SELECT 6 AS 曜日CD UNION ALL SELECT 7 AS 曜日CD
				) AS WK_曜日
	 WHERE [M_企業仕入先].[仕入先CD] = @numShiiresakiCode
	   AND [M_企業仕入先].[企業CD]         = CASE WHEN @numKigyoCode > 0 THEN @numKigyoCode ELSE [M_企業仕入先].[企業CD] END
	   AND ISNULL([M_仕入先営業所設定].[営業所CD], 0)
	                                       = CASE WHEN @numEigyoshoCode < 99999 THEN @numEigyoshoCode ELSE ISNULL([M_仕入先営業所設定].[営業所CD], 0) END
	   AND [M_店舗].[店舗CD]               = CASE WHEN @numTenpoCode > 0 THEN @numTenpoCode ELSE [M_店舗].[店舗CD] END
	   AND WK_配送ﾊﾟﾀｰﾝ.[配送ﾊﾟﾀｰﾝCD]      = CASE WHEN @numHaisouPatternCode < 99999 THEN @numHaisouPatternCode ELSE WK_配送ﾊﾟﾀｰﾝ.[配送ﾊﾟﾀｰﾝCD] END

	/***************************************************
	■基本設定の反映（配送設定）■
	***************************************************/

	--企業設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
																			WHEN 2 THEN WK_配送基本.[納品日2]
																			WHEN 3 THEN WK_配送基本.[納品日3]
																			WHEN 4 THEN WK_配送基本.[納品日4]
																			WHEN 5 THEN WK_配送基本.[納品日5]
																			WHEN 6 THEN WK_配送基本.[納品日6]
																			WHEN 7 THEN WK_配送基本.[納品日7] END > -1
								   THEN 1 ELSE 0 END
		  ,[発注日]         = '9999/99/99'
		  ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
											  WHEN 2 THEN WK_配送基本.[発注曜日2]
											  WHEN 3 THEN WK_配送基本.[発注曜日3]
											  WHEN 4 THEN WK_配送基本.[発注曜日4]
											  WHEN 5 THEN WK_配送基本.[発注曜日5]
											  WHEN 6 THEN WK_配送基本.[発注曜日6]
											  WHEN 7 THEN WK_配送基本.[発注曜日7] END
		  ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
											  WHEN 2 THEN WK_配送基本.[納品日2]
											  WHEN 3 THEN WK_配送基本.[納品日3]
											  WHEN 4 THEN WK_配送基本.[納品日4]
											  WHEN 5 THEN WK_配送基本.[納品日5]
											  WHEN 6 THEN WK_配送基本.[納品日6]
											  WHEN 7 THEN WK_配送基本.[納品日7] END
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日1]
					   ,[納品日2]
					   ,[納品日3]
					   ,[納品日4]
					   ,[納品日5]
					   ,[納品日6]
					   ,[納品日7]
					   ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
					   ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
					   ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
					   ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
					   ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
					   ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
					   ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
				   FROM [M_配送基本2014_追加] WITH(NOLOCK)
				  WHERE [営業所CD] = 0
					AND [店舗CD]   = 0
				) AS WK_配送基本
		ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

	--営業所設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
																			WHEN 2 THEN WK_配送基本.[納品日2]
																			WHEN 3 THEN WK_配送基本.[納品日3]
																			WHEN 4 THEN WK_配送基本.[納品日4]
																			WHEN 5 THEN WK_配送基本.[納品日5]
																			WHEN 6 THEN WK_配送基本.[納品日6]
																			WHEN 7 THEN WK_配送基本.[納品日7] END > -1
								   THEN 1 ELSE 0 END
		  ,[発注日]         = '9999/99/99'
		  ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
											  WHEN 2 THEN WK_配送基本.[発注曜日2]
											  WHEN 3 THEN WK_配送基本.[発注曜日3]
											  WHEN 4 THEN WK_配送基本.[発注曜日4]
											  WHEN 5 THEN WK_配送基本.[発注曜日5]
											  WHEN 6 THEN WK_配送基本.[発注曜日6]
											  WHEN 7 THEN WK_配送基本.[発注曜日7] END
		  ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
											  WHEN 2 THEN WK_配送基本.[納品日2]
											  WHEN 3 THEN WK_配送基本.[納品日3]
											  WHEN 4 THEN WK_配送基本.[納品日4]
											  WHEN 5 THEN WK_配送基本.[納品日5]
											  WHEN 6 THEN WK_配送基本.[納品日6]
											  WHEN 7 THEN WK_配送基本.[納品日7] END
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日1]
					   ,[納品日2]
					   ,[納品日3]
					   ,[納品日4]
					   ,[納品日5]
					   ,[納品日6]
					   ,[納品日7]
					   ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
					   ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
					   ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
					   ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
					   ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
					   ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
					   ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
				   FROM [M_配送基本2014_追加] WITH(NOLOCK)
				  WHERE [営業所CD] > 0
					AND [店舗CD]   = 0
				) AS WK_配送基本
		ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_配送基本.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
	   AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

	--店舗設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
																			WHEN 2 THEN WK_配送基本.[納品日2]
																			WHEN 3 THEN WK_配送基本.[納品日3]
																			WHEN 4 THEN WK_配送基本.[納品日4]
																			WHEN 5 THEN WK_配送基本.[納品日5]
																			WHEN 6 THEN WK_配送基本.[納品日6]
																			WHEN 7 THEN WK_配送基本.[納品日7] END > -1
								   THEN 1 ELSE 0 END
		  ,[発注日]         = '9999/99/99'
		  ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
											  WHEN 2 THEN WK_配送基本.[発注曜日2]
											  WHEN 3 THEN WK_配送基本.[発注曜日3]
											  WHEN 4 THEN WK_配送基本.[発注曜日4]
											  WHEN 5 THEN WK_配送基本.[発注曜日5]
											  WHEN 6 THEN WK_配送基本.[発注曜日6]
											  WHEN 7 THEN WK_配送基本.[発注曜日7] END
		  ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
											  WHEN 2 THEN WK_配送基本.[納品日2]
											  WHEN 3 THEN WK_配送基本.[納品日3]
											  WHEN 4 THEN WK_配送基本.[納品日4]
											  WHEN 5 THEN WK_配送基本.[納品日5]
											  WHEN 6 THEN WK_配送基本.[納品日6]
											  WHEN 7 THEN WK_配送基本.[納品日7] END
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日1]
					   ,[納品日2]
					   ,[納品日3]
					   ,[納品日4]
					   ,[納品日5]
					   ,[納品日6]
					   ,[納品日7]
					   ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
					   ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
					   ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
					   ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
					   ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
					   ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
					   ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
				   FROM [M_配送基本2014_追加] WITH(NOLOCK)
				  WHERE [営業所CD] = 0
					AND [店舗CD]   > 0
				) AS WK_配送基本
		ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_配送基本.[店舗CD]      = [WM_配送締時間設定_仕入先].[店舗CD]
	   AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

	/***************************************************
	■臨時設定の反映（配送設定）■
	***************************************************/

	--全企業設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = 1
		  ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
		  ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
		  ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日]
					   ,[発注日]
					   ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [企業CD]   = 0
					AND [営業所CD] = 0
					AND [店舗CD]   = 0
				) AS WK_仕入先ｶﾚﾝﾀﾞ
		ON WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
	   AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

	--全営業所設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = 1
		  ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
		  ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
		  ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日]
					   ,[発注日]
					   ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [企業CD]   = 0
					AND [営業所CD] > 0
					AND [店舗CD]   = 0
				) AS WK_仕入先ｶﾚﾝﾀﾞ
		ON WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
	   AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

	--企業設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = 1
		  ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
		  ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
		  ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日]
					   ,[発注日]
					   ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [営業所CD] = 0
					AND [店舗CD]   = 0
				) AS WK_仕入先ｶﾚﾝﾀﾞ
		ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
	   AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

	--営業所設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = 1
		  ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
		  ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
		  ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日]
					   ,[発注日]
					   ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [営業所CD] > 0
					AND [店舗CD]   = 0
				) AS WK_仕入先ｶﾚﾝﾀﾞ
		ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
	   AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

	--店舗設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [設定存在フラグ] = 1
		  ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
		  ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
		  ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[納品日]
					   ,[発注日]
					   ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
				   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
				  WHERE [休日区分] = 1
					AND [営業所CD] = 0
					AND [店舗CD]   > 0
				) AS WK_仕入先ｶﾚﾝﾀﾞ
		ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[店舗CD]      = [WM_配送締時間設定_仕入先].[店舗CD]
	   AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
	   AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

	/***************************************************
	■発注締時間の反映（基本・臨時まとめて）■
	***************************************************/

	--全企業設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [発注締時間] = WK_発注締時間.[発注締時間]
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[発注日]
					   ,[発注曜日]
					   ,[発注締時間]
				   FROM [M_発注締時間_追加] WITH(NOLOCK)
				  WHERE [企業CD]   = 0
					AND [営業所CD] = 0
					AND [店舗CD]   = 0
				) AS WK_発注締時間
		ON WK_発注締時間.[仕入先CD] = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
				AND WK_発注締時間.[発注曜日] = [WM_配送締時間設定_仕入先].[発注曜日])
			OR (    WK_発注締時間.[発注日] <> '9999/99/99'
				AND WK_発注締時間.[発注日] = [WM_配送締時間設定_仕入先].[発注日]))
	   AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[設定存在フラグ] = 1

	--全営業所設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [発注締時間] = WK_発注締時間.[発注締時間]
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[発注日]
					   ,[発注曜日]
					   ,[発注締時間]
				   FROM [M_発注締時間_追加] WITH(NOLOCK)
				  WHERE [企業CD]   = 0
					AND [営業所CD] > 0
					AND [店舗CD]   = 0
				) AS WK_発注締時間
		ON WK_発注締時間.[仕入先CD] = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_発注締時間.[営業所CD] = [WM_配送締時間設定_仕入先].[営業所CD]
	   AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
				AND WK_発注締時間.[発注曜日] = [WM_配送締時間設定_仕入先].[発注曜日])
			OR (    WK_発注締時間.[発注日] <> '9999/99/99'
				AND WK_発注締時間.[発注日] = [WM_配送締時間設定_仕入先].[発注日]))
	   AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[設定存在フラグ] = 1

	--企業設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [発注締時間] = WK_発注締時間.[発注締時間]
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[発注日]
					   ,[発注曜日]
					   ,[発注締時間]
				   FROM [M_発注締時間_追加] WITH(NOLOCK)
				  WHERE [営業所CD] = 0
					AND [店舗CD]   = 0
				) AS WK_発注締時間
		ON WK_発注締時間.[企業CD]   = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_発注締時間.[仕入先CD] = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
				AND WK_発注締時間.[発注曜日] = [WM_配送締時間設定_仕入先].[発注曜日])
			OR (    WK_発注締時間.[発注日] <> '9999/99/99'
				AND WK_発注締時間.[発注日] = [WM_配送締時間設定_仕入先].[発注日]))
	   AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[設定存在フラグ] = 1

	--営業所設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [発注締時間] = WK_発注締時間.[発注締時間]
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[発注日]
					   ,[発注曜日]
					   ,[発注締時間]
				   FROM [M_発注締時間_追加] WITH(NOLOCK)
				  WHERE [営業所CD] > 0
					AND [店舗CD]   = 0
				) AS WK_発注締時間
		ON WK_発注締時間.[企業CD]   = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_発注締時間.[仕入先CD] = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_発注締時間.[営業所CD] = [WM_配送締時間設定_仕入先].[営業所CD]
	   AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
				AND WK_発注締時間.[発注曜日] = [WM_配送締時間設定_仕入先].[発注曜日])
			OR (    WK_発注締時間.[発注日] <> '9999/99/99'
				AND WK_発注締時間.[発注日] = [WM_配送締時間設定_仕入先].[発注日]))
	   AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[設定存在フラグ] = 1

	--店舗設定
	UPDATE [WM_配送締時間設定_仕入先]
	   SET [発注締時間] = WK_発注締時間.[発注締時間]
	  FROM [WM_配送締時間設定_仕入先]
	 INNER JOIN (SELECT [企業CD]
					   ,[仕入先CD]
					   ,[営業所CD]
					   ,[店舗CD]
					   ,[配送ﾊﾟﾀｰﾝCD]
					   ,[発注日]
					   ,[発注曜日]
					   ,[発注締時間]
				   FROM [M_発注締時間_追加] WITH(NOLOCK)
				  WHERE [営業所CD] = 0
					AND [店舗CD]   > 0
				) AS WK_発注締時間
		ON WK_発注締時間.[企業CD]   = [WM_配送締時間設定_仕入先].[企業CD]
	   AND WK_発注締時間.[仕入先CD] = [WM_配送締時間設定_仕入先].[仕入先CD]
	   AND WK_発注締時間.[店舗CD]   = [WM_配送締時間設定_仕入先].[店舗CD]
	   AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
				AND WK_発注締時間.[発注曜日] = [WM_配送締時間設定_仕入先].[発注曜日])
			OR (    WK_発注締時間.[発注日] <> '9999/99/99'
				AND WK_発注締時間.[発注日] = [WM_配送締時間設定_仕入先].[発注日]))
	   AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
			OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
	 WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
	   AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
	   AND [WM_配送締時間設定_仕入先].[設定存在フラグ] = 1

	/***************************************************
	■設定が存在していないレコードは削除■
	***************************************************/
	DELETE FROM [WM_配送締時間設定_仕入先]
	 WHERE [作成日時] = @varCreateDateTime
	   AND [AspitID]  = @varAspitID
	   AND (   [設定存在フラグ] = 0
			OR [発注締時間] = '')
    
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO