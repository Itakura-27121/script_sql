if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [dbo].[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤]
--****** 備考		  : ビュー[VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ]を基に新規作成
--****** 更新履歴     : Rev 15.5.7 No.15_008 勤怠DL(TimePro) 新規作成 森川
--*************************************************************

CREATE VIEW VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤

AS

SELECT WK_勤怠F.[企業CD]
      ,WK_勤怠F.[社員CD]
      ,WK_勤怠F.[年月日]
      ,ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[打刻日時], '') AS 打刻日時
      ,WK_勤怠F.[打刻区分]
      ,ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[入力店舗CD],0) AS 入力店舗CD
      ,ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[まるめ時刻], '') AS まるめ時刻
      ,ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[処理ステータス], -1) AS 処理ステータス
      ,WK_勤怠F.[修正時刻]
      ,WK_勤怠F.[店舗CD] AS 勤怠F_店舗CD
      -- 以下、タイムプロ勤怠データ連携用項目
      ,LEFT(REPLACE(REPLACE(REPLACE(ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[打刻日時], ''),'/',''),':',''),' ',''),12) AS タイムプロ_打刻日時
      ,REPLACE(LEFT(ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[打刻日時], ''),10),'/','') AS タイムプロ_打刻日
      ,REPLACE(SUBSTRING(ISNULL([B_ﾀｲﾑﾚｺｰﾀﾞｰF].[打刻日時], ''),12, 5),':','') AS タイムプロ_打刻時刻
      ,REPLACE(WK_勤怠F.[年月日],'/','') + REPLACE(WK_勤怠F.[修正時刻],':','') AS タイムプロ_修正日時
      ,CASE WK_勤怠F.[打刻区分]
       WHEN 1 THEN '01'
       WHEN 2 THEN '02'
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
		FROM [B_勤怠F]
		WHERE [B_勤怠F].[勤務区分] in (0,1)
		AND [B_勤怠F].[出勤時間] IS NOT NULL
		AND [B_勤怠F].[出勤時間] <> ''
	UNION ALL
		SELECT
			 [B_勤怠F].[企業CD]
			,[B_勤怠F].[社員CD]
			,[B_勤怠F].[年月日]
			,[B_勤怠F].[店舗CD]
			,[B_勤怠F].[退勤時間] AS 修正時刻
			,2 AS 打刻区分
		FROM [B_勤怠F]
		WHERE [B_勤怠F].[勤務区分] in (0,1)
		AND [B_勤怠F].[退勤時間] IS NOT NULL
		AND [B_勤怠F].[退勤時間] <> ''
  ) AS WK_勤怠F
  LEFT JOIN [B_ﾀｲﾑﾚｺｰﾀﾞｰF]
   ON [B_ﾀｲﾑﾚｺｰﾀﾞｰF].[企業CD] = WK_勤怠F.[企業CD]
   AND [B_ﾀｲﾑﾚｺｰﾀﾞｰF].[社員CD] = WK_勤怠F.[社員CD]
   AND [B_ﾀｲﾑﾚｺｰﾀﾞｰF].[年月日] = WK_勤怠F.[年月日]
   AND [B_ﾀｲﾑﾚｺｰﾀﾞｰF].[打刻区分] = WK_勤怠F.[打刻区分]

  LEFT JOIN [M_企業]
    ON [M_企業].[企業CD] = WK_勤怠F.[企業CD]
  LEFT JOIN [M_社員]
    ON [M_社員].[企業CD] = WK_勤怠F.[企業CD]
   AND [M_社員].[社員CD] = WK_勤怠F.[社員CD]
  LEFT JOIN [M_店舗] AS 所属店舗
    ON 所属店舗.[企業CD] = [M_社員].[企業CD]
   AND 所属店舗.[店舗CD] = CASE WHEN WK_勤怠F.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
  LEFT JOIN [M_部署] AS 所属部署
    ON 所属部署.[企業CD] = [M_社員].[企業CD]
   AND 所属部署.[部署CD] = CASE WHEN WK_勤怠F.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
  LEFT JOIN [M_管理区分] AS 管理区分1
    ON 管理区分1.[企業CD]     = M_社員.[企業CD]
   AND 管理区分1.[管理区分CD] = M_社員.[管理区分]
  LEFT JOIN [M_管理区分] AS 管理区分2
    ON 管理区分2.[企業CD]     = M_社員.[企業CD]
   AND 管理区分2.[管理区分CD] = M_社員.[管理区分2]
  LEFT JOIN [M_管理区分] AS 管理区分3
    ON 管理区分3.[企業CD]     = M_社員.[企業CD]
   AND 管理区分3.[管理区分CD] = M_社員.[管理区分3]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

