/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: VB_勤怠F					 
//  版数		: 001								 
//  機能概要	: ダウンロード用			 			 
//  更新履歴	: 2005/05/11 Ver 5.5.11 新規作成 BY 山村
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠F]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_勤怠F]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VB_勤怠F

AS

SELECT 
	[企業CD] ,
	[社員CD] ,
	[年月日] ,
	[店舗CD] ,
	[部署CD] ,
	[勤務区分]	,
	[打刻出勤時間] ,
	[打刻退勤時間] ,
	[打刻休憩1開始時間] ,
	[打刻休憩1終了時間]	,
	[打刻休憩2開始時間]	,
	[打刻休憩2終了時間]	,
	[打刻休憩3開始時間]	,
	[打刻休憩3終了時間]	,
	[出勤時間] ,
	[退勤時間] ,
	[休憩1開始時間]	,
	[休憩1終了時間] ,
	[休憩2開始時間]	,
	[休憩2終了時間]	,
	[休憩3開始時間]	,
	[休憩3終了時間]	,
	[実労働時間] ,
	[単価1時間]	,
	[単価2時間]	,
	[単価3時間]	,
	[単価4時間]	,
	[休憩1時間]	,
	[休憩2時間] ,
	[休憩3時間] ,
	[普通残業時間],
	[深夜残業時間] ,
	[休出残業時間] ,
	[遅刻時間] ,
	[早退時間] ,
	[入力店舗CD] ,
	[応援ﾌﾗｸﾞ] ,
	[備考] ,
	[ﾕｰｻﾞID] ,
	[更新日付] 
	
FROM B_勤怠F

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

