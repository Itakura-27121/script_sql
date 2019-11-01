if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤_休憩あり]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤_休憩あり]
--****** 備考		  : ビュー[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ]を基に新規作成
--******    		  :   - 休憩時間情報を追加
--******    		  :   - 勤怠Fの取得条件「勤務区分」を削除
--******    		  :   - B_ﾀｲﾑﾚｺｰﾀﾞｰFのJOINを削除（打刻情報は勤怠Fから出力、ﾀｲﾑﾚｺｰﾀﾞｰF項目削除：入力店舗、処理ステータス、まるめ時刻）
--****** 更新履歴     : Rev 16.5.20  新規作成　No.16_018 アマノタイムプロ連携（休憩時間項目追加）対応 by 高木
--*************************************************************

CREATE VIEW [dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤_休憩あり]

AS

SELECT WK_勤怠F.[企業CD]
      ,WK_勤怠F.[社員CD]
      ,WK_勤怠F.[年月日]
      ,ISNULL([WK_勤怠F].[打刻日時], '') AS 打刻日時
      ,WK_勤怠F.[打刻区分]
      ,WK_勤怠F.[修正時刻]
      ,WK_勤怠F.[店舗CD] AS 勤怠F_店舗CD
      -- 以下、タイムプロ勤怠データ連携用項目
      ,LEFT(REPLACE(REPLACE(REPLACE(ISNULL([WK_勤怠F].[打刻日時], ''),'/',''),':',''),' ',''),12) AS タイムプロ_打刻日時
      ,CASE WHEN LEN(ISNULL([WK_勤怠F].[打刻日時], '')) > 5 THEN 
          REPLACE(LEFT(ISNULL([WK_勤怠F].[打刻日時], ''),10),'/','') 
	   ELSE
	      ''
	   END AS タイムプロ_打刻日
      ,CASE WHEN LEN(ISNULL([WK_勤怠F].[打刻日時], '')) > 5 THEN 
	      REPLACE(SUBSTRING(ISNULL([WK_勤怠F].[打刻日時], ''),12, 5),':','')
	   ELSE
		  REPLACE(ISNULL([WK_勤怠F].[打刻日時], ''),':','')
	   END AS タイムプロ_打刻時刻
      ,REPLACE(WK_勤怠F.[年月日],'/','') + REPLACE(WK_勤怠F.[修正時刻],':','') AS タイムプロ_修正日時
      ,CASE WK_勤怠F.[打刻区分]
       WHEN 1 THEN '01'
       WHEN 2 THEN '02'
       WHEN 3 THEN '03'
       WHEN 4 THEN '04'
       WHEN 5 THEN '05'
       WHEN 6 THEN '06'
       WHEN 7 THEN '07'
       WHEN 8 THEN '08'
       END AS タイムプロ_出退区分
      -- 以下、バッチ用必須項目
      ,ISNULL([M_社員].[氏名], '') AS 氏名
      ,[M_社員].[社員区分] AS 社員区分
      ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
      ,ISNULL(所属店舗.[店舗CD], 0) AS 店舗CD
      ,ISNULL(所属店舗.[店舗名称], '') AS 店舗名称
      ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
      ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
      ,ISNULL(所属部署.[部署CD], 0) AS 部署CD
      ,ISNULL(所属部署.[部署名称], '') AS 部署名称
      ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
      ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
      ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
      ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
      ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
      ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
      ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
      ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
  FROM (
		SELECT
			[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[出勤時間] AS 修正時刻
			,1 AS 打刻区分
			,[B_勤怠F].[打刻出勤時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆出勤
		WHERE [B_勤怠F].[出勤時間] IS NOT NULL
		AND [B_勤怠F].[出勤時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[退勤時間] AS 修正時刻
			,2 AS 打刻区分
			,[B_勤怠F].[打刻退勤時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆退勤
		WHERE [B_勤怠F].[退勤時間] IS NOT NULL
		AND [B_勤怠F].[退勤時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩1開始時間] AS 修正時刻
			,3 AS 打刻区分
			,[B_勤怠F].[打刻休憩1開始時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休1開始
		WHERE [B_勤怠F].[休憩1開始時間] IS NOT NULL
		AND [B_勤怠F].[休憩1開始時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩1終了時間] AS 修正時刻
			,4 AS 打刻区分
			,[B_勤怠F].[打刻休憩1終了時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休1終了
		WHERE [B_勤怠F].[休憩1終了時間] IS NOT NULL
		AND [B_勤怠F].[休憩1終了時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩2開始時間] AS 修正時刻
			,5 AS 打刻区分
			,[B_勤怠F].[打刻休憩2開始時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休2開始
		WHERE [B_勤怠F].[休憩2開始時間] IS NOT NULL
		AND [B_勤怠F].[休憩2開始時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩2終了時間] AS 修正時刻
			,6 AS 打刻区分
			,[B_勤怠F].[打刻休憩2終了時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休2終了
		WHERE [B_勤怠F].[休憩2終了時間] IS NOT NULL
		AND [B_勤怠F].[休憩2終了時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩3開始時間] AS 修正時刻
			,7 AS 打刻区分
			,[B_勤怠F].[打刻休憩3開始時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休3開始
		WHERE [B_勤怠F].[休憩3開始時間] IS NOT NULL
		AND [B_勤怠F].[休憩3開始時間] <> ''
	UNION ALL
		SELECT
				[B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[休憩3終了時間] AS 修正時刻
			,8 AS 打刻区分
			,[B_勤怠F].[打刻休憩3終了時間] AS 打刻日時
		FROM [B_勤怠F] WITH(NOLOCK)  -- ◆休3終了
		WHERE [B_勤怠F].[休憩3終了時間] IS NOT NULL
		AND [B_勤怠F].[休憩3終了時間] <> ''
  ) AS WK_勤怠F
  LEFT JOIN [M_企業] WITH(NOLOCK)
    ON [M_企業].[企業CD] = WK_勤怠F.[企業CD]
  LEFT JOIN [M_社員] WITH(NOLOCK)
    ON [M_社員].[企業CD] = WK_勤怠F.[企業CD]
   AND [M_社員].[社員CD] = WK_勤怠F.[社員CD]
  LEFT JOIN [M_店舗] AS 所属店舗 WITH(NOLOCK)
    ON 所属店舗.[企業CD] = [M_社員].[企業CD]
   AND 所属店舗.[店舗CD] = CASE WHEN WK_勤怠F.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
  LEFT JOIN [M_部署] AS 所属部署 WITH(NOLOCK)
    ON 所属部署.[企業CD] = [M_社員].[企業CD]
   AND 所属部署.[部署CD] = CASE WHEN WK_勤怠F.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
  LEFT JOIN [M_管理区分] AS 管理区分1 WITH(NOLOCK)
    ON 管理区分1.[企業CD]     = M_社員.[企業CD]
   AND 管理区分1.[管理区分CD] = M_社員.[管理区分]
  LEFT JOIN [M_管理区分] AS 管理区分2 WITH(NOLOCK)
    ON 管理区分2.[企業CD]     = M_社員.[企業CD]
   AND 管理区分2.[管理区分CD] = M_社員.[管理区分2]
  LEFT JOIN [M_管理区分] AS 管理区分3 WITH(NOLOCK)
    ON 管理区分3.[企業CD]     = M_社員.[企業CD]
   AND 管理区分3.[管理区分CD] = M_社員.[管理区分3]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

