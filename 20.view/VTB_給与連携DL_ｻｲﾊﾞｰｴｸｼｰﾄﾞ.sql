if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_ｻｲﾊﾞｰｴｸｼｰﾄﾞ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_ｻｲﾊﾞｰｴｸｼｰﾄﾞ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [toho].[VTB_給与連携DL_ｻｲﾊﾞｰｴｸｼｰﾄﾞ]
--****** 更新履歴     : Rev 17.8.9 No.16_048 サイバーエクシード連携（#1001）新規作成 by 吉村み
--*************************************************************

CREATE VIEW VTB_給与連携DL_ｻｲﾊﾞｰｴｸｼｰﾄﾞ

AS

SELECT
   [W_DL_B_勤怠F].[SESSIONID]
  ,[W_DL_B_勤怠F].[作成日時]
  ,[W_DL_B_勤怠F].[サーバー名]
  ,[M_企業].[企業CD]
  ,[W_DL_B_勤怠F].[社員CD]
  ,[W_DL_B_勤怠F].[年月日]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻出勤時間],'') = '' THEN ''
   ELSE CASE DATEDIFF(d,CONVERT(datetime,[W_DL_B_勤怠F].[年月日],111),CONVERT(datetime,LEFT ([W_DL_B_勤怠F].[打刻出勤時間], 10),111))
			WHEN -1 THEN '0' --前日
			WHEN 0  THEN '1' --当日
			WHEN 1  THEN '2' --翌日
			WHEN 2  THEN '3' --翌々日
	    END
   END AS 打刻出勤時間フラグ
  ,1 AS 出勤時間フラグ--当日
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻出勤時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻出勤時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻出勤時間],12, 5),':',''),3)
	   ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻出勤時間],12, 5),':','') END
   END AS [打刻出勤時間]
  ,CASE WHEN LEFT([W_DL_B_勤怠F].[出勤時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[出勤時間],':',''),3)
   ELSE REPLACE([W_DL_B_勤怠F].[出勤時間],':','')
   END AS [出勤時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻退勤時間],'') = '' THEN ''
   ELSE CASE DATEDIFF(d,CONVERT(datetime,[W_DL_B_勤怠F].[年月日],111),CONVERT(datetime,LEFT ([W_DL_B_勤怠F].[打刻退勤時間], 10),111))
			WHEN -1 THEN '0' --前日
			WHEN 0  THEN '1' --当日
			WHEN 1  THEN '2' --翌日
			WHEN 2  THEN '3' --翌々日
	    END
   END AS 打刻退勤時間フラグ
  ,CASE WHEN [W_DL_B_勤怠F].[出勤時間] <= [W_DL_B_勤怠F].[退勤時間] THEN 1--当日
   ELSE 2--翌日
   END AS 退勤時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻退勤時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻退勤時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻退勤時間],12, 5),':',''),3)
	   ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻退勤時間],12, 5),':','') END
   END AS [打刻退勤時間]
  ,CASE WHEN LEFT([W_DL_B_勤怠F].[退勤時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[退勤時間],':',''),3)
   ELSE REPLACE([W_DL_B_勤怠F].[退勤時間],':','')
   END AS [退勤時間]
  ,[W_DL_B_勤怠F].[打刻休憩1開始時間フラグ]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩1開始時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩1開始時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩1開始時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩1開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1開始時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1開始時間],12, 5),':',''),3)
	   ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1開始時間],12, 5),':','') END
   END AS [打刻休憩1開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩1開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩1開始時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩1開始時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩1開始時間],':','') END
   END AS [休憩1開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩1終了時間],'') = '' THEN '' 
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩1終了時間]) = 16 THEN
			CASE DATEDIFF(d,CONVERT(datetime,[W_DL_B_勤怠F].[年月日],111),CONVERT(datetime,LEFT ([W_DL_B_勤怠F].[打刻休憩1終了時間], 10),111))
				WHEN -1 THEN '0' --前日
				WHEN 0  THEN '1' --当日
				WHEN 1  THEN '2' --翌日
				WHEN 2  THEN '3' --翌々日
			END
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩1終了時間]) = 5 THEN
		    CASE WHEN RIGHT([W_DL_B_勤怠F].[打刻休憩1開始時間],5) <= [W_DL_B_勤怠F].[打刻休憩1終了時間] THEN CONVERT(varchar,[打刻休憩1開始時間フラグ])
            ELSE CONVERT(varchar,[打刻休憩1開始時間フラグ] + 1)
            END 
   END AS 打刻休憩1終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩1終了時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩1終了時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩1終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩1終了時間],'') = '' THEN ''
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩1終了時間]) = 16 THEN
			CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1終了時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1終了時間],12, 5),':',''),3)
			ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩1終了時間],12, 5),':','') END
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩1終了時間]) = 5 THEN
			CASE WHEN LEFT([W_DL_B_勤怠F].[打刻休憩1終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[打刻休憩1終了時間],':',''),3)
			ELSE REPLACE([W_DL_B_勤怠F].[打刻休憩1終了時間],':','') END
   END AS [打刻休憩1終了時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩1終了時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩1終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩1終了時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩1終了時間],':','') END
   END AS [休憩1終了時間]
  ,[W_DL_B_勤怠F].[打刻休憩2開始時間フラグ]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩2開始時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩2開始時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩2開始時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩2開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2開始時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2開始時間],12, 5),':',''),3)
	   ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2開始時間],12, 5),':','') END
   END AS [打刻休憩2開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩2開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩2開始時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩2開始時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩2開始時間],':','') END
   END AS [休憩2開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩2終了時間],'') = '' THEN '' 
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩2終了時間]) = 16 THEN
			CASE DATEDIFF(d,CONVERT(datetime,[W_DL_B_勤怠F].[年月日],111),CONVERT(datetime,LEFT ([W_DL_B_勤怠F].[打刻休憩2終了時間], 10),111))
				WHEN -1 THEN '0' --前日
				WHEN 0  THEN '1' --当日
				WHEN 1  THEN '2' --翌日
				WHEN 2  THEN '3' --翌々日
			END		 
		WHEN LEN([W_DL_B_勤怠F].[打刻休憩2終了時間]) = 5 THEN
		    CASE WHEN RIGHT([W_DL_B_勤怠F].[打刻休憩2開始時間],5) <= [W_DL_B_勤怠F].[打刻休憩2終了時間] THEN CONVERT(varchar,[打刻休憩2開始時間フラグ])
            ELSE CONVERT(varchar,[打刻休憩2開始時間フラグ] + 1)
            END  
   END AS 打刻休憩2終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩2終了時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩2終了時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩2終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩2終了時間],'') = '' THEN ''
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩2終了時間]) = 16 THEN
			CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2終了時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2終了時間],12, 5),':',''),3)
			ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩2終了時間],12, 5),':','') END
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩2終了時間]) = 5 THEN
			CASE WHEN LEFT([W_DL_B_勤怠F].[打刻休憩2終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[打刻休憩2終了時間],':',''),3)
			ELSE REPLACE([W_DL_B_勤怠F].[打刻休憩2終了時間],':','') END
   END AS [打刻休憩2終了時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩2終了時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩2終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩2終了時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩2終了時間],':','') END
   END AS [休憩2終了時間]
  ,[W_DL_B_勤怠F].[打刻休憩3開始時間フラグ]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩3開始時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩3開始時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩3開始時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩3開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3開始時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3開始時間],12, 5),':',''),3)
	   ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3開始時間],12, 5),':','') END
   END AS [打刻休憩3開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩3開始時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩3開始時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩3開始時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩3開始時間],':','') END
   END AS [休憩3開始時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩3終了時間],'') = '' THEN '' 
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩3終了時間]) = 16 THEN
			CASE DATEDIFF(d,CONVERT(datetime,[W_DL_B_勤怠F].[年月日],111),CONVERT(datetime,LEFT ([W_DL_B_勤怠F].[打刻休憩3終了時間], 10),111))
				WHEN -1 THEN '0' --前日
				WHEN 0  THEN '1' --当日
				WHEN 1  THEN '2' --翌日
				WHEN 2  THEN '3' --翌々日
			END		 
		WHEN LEN([W_DL_B_勤怠F].[打刻休憩3終了時間]) = 5 THEN
		    CASE WHEN RIGHT([W_DL_B_勤怠F].[打刻休憩3開始時間],5) <= [W_DL_B_勤怠F].[打刻休憩3終了時間] THEN CONVERT(varchar,[打刻休憩3開始時間フラグ])
            ELSE CONVERT(varchar,[打刻休憩3開始時間フラグ] + 1)
            END 
   END AS 打刻休憩3終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩3終了時間],'') = '' THEN '' 
        WHEN [W_DL_B_勤怠F].[出勤時間] <= ISNULL([W_DL_B_勤怠F].[休憩3終了時間],'') THEN '1'--当日
   ELSE '2'--翌日
   END AS 休憩3終了時間フラグ
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[打刻休憩3終了時間],'') = '' THEN ''
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩3終了時間]) = 16 THEN
			CASE WHEN LEFT(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3終了時間],12, 5),1) = '0' THEN RIGHT(REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3終了時間],12, 5),':',''),3)
			ELSE REPLACE(SUBSTRING([W_DL_B_勤怠F].[打刻休憩3終了時間],12, 5),':','') END
        WHEN LEN([W_DL_B_勤怠F].[打刻休憩3終了時間]) = 5 THEN
			CASE WHEN LEFT([W_DL_B_勤怠F].[打刻休憩3終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[打刻休憩3終了時間],':',''),3)
			ELSE REPLACE([W_DL_B_勤怠F].[打刻休憩3終了時間],':','') END
   END AS [打刻休憩3終了時間]
  ,CASE WHEN ISNULL([W_DL_B_勤怠F].[休憩3終了時間],'') = '' THEN ''
   ELSE
       CASE WHEN LEFT([W_DL_B_勤怠F].[休憩3終了時間],1) = '0' THEN RIGHT(REPLACE([W_DL_B_勤怠F].[休憩3終了時間],':',''),3)
	   ELSE REPLACE([W_DL_B_勤怠F].[休憩3終了時間],':','') END
   END AS [休憩3終了時間]
  ,'1' AS デイリー演算--固定
  ,ISNULL([M_社員].[氏名], '') AS 氏名
  ,[M_社員].[社員区分] AS 社員区分
  ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
  ,ISNULL([所属店舗].[店舗CD], 0) AS [店舗CD]
  ,ISNULL([所属店舗].[店舗名称], '') AS [店舗名称]
  ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
  ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
  ,ISNULL([所属部署].[部署CD], 0) AS [部署CD]
  ,ISNULL([所属部署].[部署名称], '') AS [部署名称]
  ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
  ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
  ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
  ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
  ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
  ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
  ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
  ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称 
FROM
  (
    SELECT
       [SESSIONID]
      ,[作成日時]
      ,[サーバー名]
      ,[企業CD]
      ,[社員CD]
      ,[年月日]
      ,[打刻出勤時間]
      ,[出勤時間]
      ,[打刻退勤時間]
      ,[退勤時間]
      ,[打刻休憩1開始時間]
      ,[休憩1開始時間]
      ,[打刻休憩1終了時間]
      ,[休憩1終了時間]
      ,[打刻休憩2開始時間]
      ,[休憩2開始時間]
      ,[打刻休憩2終了時間]
      ,[休憩2終了時間]
      ,[打刻休憩3開始時間]
      ,[休憩3開始時間]
      ,[打刻休憩3終了時間]
      ,[休憩3終了時間]
      ,CASE WHEN ISNULL([打刻休憩1開始時間], '') = '' THEN ''
       ELSE CASE DATEDIFF(d,CONVERT(datetime,[年月日],111),CONVERT(datetime,LEFT ([打刻休憩1開始時間], 10),111))
    	    WHEN -1 THEN '0' --前日
    	    WHEN 0  THEN '1' --当日
    	    WHEN 1  THEN '2' --翌日
    	    WHEN 2  THEN '3' --翌々日
    	    END
       END AS 打刻休憩1開始時間フラグ
      ,CASE WHEN ISNULL([打刻休憩2開始時間], '') = '' THEN ''
       ELSE CASE DATEDIFF(d,CONVERT(datetime,[年月日],111),CONVERT(datetime,LEFT ([打刻休憩2開始時間], 10),111))
    	    WHEN -1 THEN '0' --前日
    	    WHEN 0  THEN '1' --当日
    	    WHEN 1  THEN '2' --翌日
    	    WHEN 2  THEN '3' --翌々日
    	    END
       END AS 打刻休憩2開始時間フラグ
      ,CASE WHEN ISNULL([打刻休憩3開始時間], '') = '' THEN ''
       ELSE CASE DATEDIFF(d,CONVERT(datetime,[年月日],111),CONVERT(datetime,LEFT ([打刻休憩3開始時間], 10),111))
    	    WHEN -1 THEN '0' --前日
    	    WHEN 0  THEN '1' --当日
    	    WHEN 1  THEN '2' --翌日
    	    WHEN 2  THEN '3' --翌々日
    	    END
       END AS 打刻休憩3開始時間フラグ
    FROM
      [W_DL_B_勤怠F] WITH(NOLOCK)
    WHERE
      [実労働時間] > 0
  ) [W_DL_B_勤怠F]
  LEFT JOIN [M_社員] WITH(NOLOCK)
    ON [M_社員].[企業CD] = [W_DL_B_勤怠F].[企業CD]
    AND [M_社員].[社員CD] = [W_DL_B_勤怠F].[社員CD]
  LEFT JOIN [M_企業] WITH(NOLOCK)
    ON [M_企業].[企業CD] = [W_DL_B_勤怠F].[企業CD] 
  LEFT JOIN [M_店舗] AS 所属店舗 WITH(NOLOCK)
    ON 所属店舗.[企業CD] = [M_社員].[企業CD] 
    AND 所属店舗.[店舗CD] = CASE WHEN [W_DL_B_勤怠F].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END 
  LEFT JOIN [M_部署] AS 所属部署 WITH(NOLOCK)
    ON 所属部署.[企業CD] = [M_社員].[企業CD] 
    AND 所属部署.[部署CD] = CASE WHEN [W_DL_B_勤怠F].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
  LEFT JOIN [M_管理区分] AS 管理区分1 WITH(NOLOCK)
    ON 管理区分1.[企業CD] = M_社員.[企業CD] 
    AND 管理区分1.[管理区分CD] = M_社員.[管理区分] 
  LEFT JOIN [M_管理区分] AS 管理区分2 WITH(NOLOCK)
    ON 管理区分2.[企業CD] = M_社員.[企業CD] 
    AND 管理区分2.[管理区分CD] = M_社員.[管理区分2] 
  LEFT JOIN [M_管理区分] AS 管理区分3 WITH(NOLOCK)
    ON 管理区分3.[企業CD] = M_社員.[企業CD] 
    AND 管理区分3.[管理区分CD] = M_社員.[管理区分3]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO