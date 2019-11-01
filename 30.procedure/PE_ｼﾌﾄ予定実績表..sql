SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_ｼﾌﾄ予定実績表
GO

CREATE  PROCEDURE PE_ｼﾌﾄ予定実績表
	 @KigyoCd 			numeric(8,0)		/* 企業CD */
	,@TempCd 			varchar(8000)		/* 店舗CD */
	,@SyainKbn 			int					/* 社員区分 */
	,@vcrTaisyobi  		varchar(10) 		/* 対象日(yyyy/mm/dd) */
	,@vcrTaisyobiFrom  	varchar(10) 		/* 対象期間開始日(yyyy/mm/dd) */
	,@vcrTaisyobiTo  	varchar(10) 		/* 対象期間終了日(yyyy/mm/dd) */
	,@BaseTime			int					/* ｼﾌﾄ開始時間 */
	,@SessionID 		varchar(20)			/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)			/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_ｼﾌﾄ予定実績表
//  版数		: 001
//  機能概要	: ｼﾌﾄ予定実績表WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴    : 2001/12/26 Rev1.0.0 by 西村
//              : 2007/02/28 Rev7.2.28 by 山村 新勤怠対応
//              : 2009/07/21 Rev9.7.21 by 鈴木 期間指定対応、ワークテーブル項目に企業CDを追加
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 */
/*---------------*/
DECLARE @intRecCnt		int						/* ﾜｰｸﾃｰﾌﾞﾙに作成されたﾚｺｰﾄﾞ数 */
DECLARE @numChkCd	 	numeric(8,0)			/* 存在チェック用 */
DECLARE @agstrQuery 		nvarchar(4000)		/* SQL文 */
DECLARE @agstrWHERE_JIN 	nvarchar(4000)		/* WHERE句 */
DECLARE @agstrWHERE_KIN 	nvarchar(4000)		/* WHERE句 */
/*ﾜｰｸ編集用*/
DECLARE @W_agstrTimeTbl		varchar(1440)		/* ﾀｲﾑﾃｰﾌﾞﾙ */
DECLARE @W_agstrOueTimeTbl	varchar(1440)		/* ﾀｲﾑﾃｰﾌﾞﾙ */
DECLARE @W_aglngTempcd		numeric(4,0)		/* 店舗CD */
DECLARE @W_aglngBusyocd		numeric(4,0)		/* 店舗CD */
DECLARE @W_agstrTempnm		varchar(50)			/* 店舗名称 */
DECLARE @W_agstrBusyonm		varchar(30)			/* 部署名称 */
DECLARE @W_aglngSyaincd		numeric(8,0)		/* 社員CD */
DECLARE @W_agstrSyainnm		varchar(20)			/* 社員名称 */
DECLARE @W_agintSyainkbn	int					/* 社員区分 */
DECLARE @W_agintTimes		Money				/* 労働時間 */
DECLARE @W_agstrNengappi	varchar(10)			/* 年月日 */
DECLARE @W_agintIdx			int					
DECLARE @W_agstrAll0		varchar(1440)			/* ｵｰﾙｾﾞﾛ */				
/*ｶｰｿﾙ用*/
DECLARE @num_Tempcd 		numeric(4,0)		/* 店舗CD */
DECLARE @num_Busyocd 		numeric(4,0)		/* 部署CD */
DECLARE @num_JTempcd 		numeric(4,0)		/* 自店舗CD */
DECLARE @num_JBusyocd 		numeric(4,0)		/* 自部署CD */
DECLARE @num_Syaincd 		numeric(8,0)		/* 社員CD */
DECLARE @vcr_Tempnm 		varchar(50)			/* 自店舗名称 */
DECLARE @vcr_Busyonm 		varchar(30)			/* 自部署名称 */
DECLARE @vcr_JTempnm 		varchar(50)			/* 店舗名称 */
DECLARE @vcr_JBusyonm 		varchar(30)			/* 部署名称 */
DECLARE @vcr_Syainnm 		varchar(20)			/* 社員名称 */
DECLARE @num_Syainkbn 		int					/* 社員区分 */
DECLARE @vcr_TimeStr		varchar(5)			/* 出勤時間 */
DECLARE @vcr_TimeEnd		varchar(5)			/* 出勤時間 */
DECLARE @vcr_HTimeStr		varchar(5)			/* 応援開始時間 */
DECLARE @vcr_HTimeEnd		varchar(5)			/* 応援終了時間 */
DECLARE @num_Times			Money				/* 労働時間 */
DECLARE @vcr_BTimeStr1		varchar(5)			/* 休憩1開始時間 */
DECLARE @vcr_BTimeEnd1		varchar(5)			/* 休憩1終了時間 */
DECLARE @vcr_BTimeStr2		varchar(5)			/* 休憩2開始時間 */
DECLARE @vcr_BTimeEnd2		varchar(5)			/* 休憩2終了時間 */
DECLARE @vcr_BTimeStr3		varchar(5)			/* 休憩3開始時間 */
DECLARE @vcr_BTimeEnd3		varchar(5)			/* 休憩3終了時間 */
DECLARE @vcr_Jitsudo		Money				/* 実労働時間 */
DECLARE @vcr_OenJitsudo		Money				/* 実労働時間 */
DECLARE @vcr_SumOenJitsudo	Money				/* 実労働時間 */
DECLARE @vcr_Nengappi       varchar(10)         /* 年月日 */

/*勤怠F格納用*/
CREATE TABLE #KINF_Tbl(
   	店舗CD			numeric(4,0)
   	,部署CD			numeric(4,0)
   	,社員CD			numeric(8,0)
   	,店舗名称  		varchar(50)
   	,部署名称		varchar(30)
   	,社員名称  		varchar(20)
   	,社員区分		int
   	,出勤時間		varchar(5)
   	,退勤時間		varchar(5)
	,休憩1開始時間	varchar(5)
	,休憩1終了時間	varchar(5)
	,休憩2開始時間	varchar(5)
	,休憩2終了時間	varchar(5)
	,休憩3開始時間	varchar(5)
	,休憩3終了時間	varchar(5)
	,労働時間		money
	,年月日         varchar(10)
)
/*人員配置F格納用*/
CREATE TABLE #JINF_Tbl(
   	店舗CD			numeric(4,0)
   	,部署CD			numeric(4,0)
   	,社員CD			numeric(8,0)
   	,店舗名称  		varchar(50)
   	,部署名称		varchar(30)
   	,社員名称  		varchar(20)
   	,社員区分		int
   	,出勤時間		varchar(5)
   	,退勤時間		varchar(5)
	,労働時間		money
	,年月日         varchar(10)
)
/*-----------------------*/
/*	初期処理	 */
/*-----------------------*/

BEGIN TRANSACTION		/* トランザクション */	

/* WHERE句作成 */
IF @vcrTaisyobi <> ''
    /* 期間指定ではない場合 */
    BEGIN
        SET @agstrWHERE_JIN = ' WHERE E_人員配置F.企業CD = ' + CONVERT(varchar,@KigyoCd)
                              + ' AND E_人員配置F.年月日 = ' + '''' + @vcrTaisyobi  + ''''
                              + ' AND E_人員配置F.勤務区分 < 2'
        SET @agstrWHERE_KIN = ' WHERE B_勤怠F.企業CD = ' + CONVERT(varchar,@KigyoCd)
                              + ' AND B_勤怠F.年月日 = ' + '''' + @vcrTaisyobi  + ''''
                              + ' AND B_勤怠F.勤務区分 < 2 AND B_勤怠F.実労働時間>0'
    END
ELSE
    /* 期間指定の場合 */
    BEGIN
        SET @agstrWHERE_JIN = ' WHERE E_人員配置F.企業CD = ' + CONVERT(varchar,@KigyoCd)
                              + ' AND E_人員配置F.年月日 >= ' + '''' + @vcrTaisyobiFrom  + ''''
                              + ' AND E_人員配置F.年月日 <= ' + '''' + @vcrTaisyobiTo  + ''''
                              + ' AND E_人員配置F.勤務区分 < 2'
        SET @agstrWHERE_KIN = ' WHERE B_勤怠F.企業CD = ' + CONVERT(varchar,@KigyoCd)
                              + ' AND B_勤怠F.年月日 >= ' + '''' + @vcrTaisyobiFrom  + ''''
                              + ' AND B_勤怠F.年月日 <= ' + '''' + @vcrTaisyobiTo  + ''''
                              + ' AND B_勤怠F.勤務区分 < 2 AND B_勤怠F.実労働時間>0'
    END
/* WHERE句作成(店舗CD) */
IF @TempCd <> '0' 
    BEGIN
    SET @agstrWHERE_JIN = @agstrWHERE_JIN + ' AND E_人員配置F.店舗CD IN (' + @TempCd + ')'
    END
/* WHERE句作成(社員区分) */
IF @SyainKbn = 0
    /* 社員のみの場合 */
    BEGIN
    SET @agstrWHERE_JIN = @agstrWHERE_JIN + ' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
    SET @agstrWHERE_KIN = @agstrWHERE_KIN + ' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
    END
IF @SyainKbn = 1
    /* PAのみの場合 */
    BEGIN
    SET @agstrWHERE_JIN = @agstrWHERE_JIN + ' AND M_社員.社員区分 <> 0'
    SET @agstrWHERE_KIN = @agstrWHERE_KIN + ' AND M_社員.社員区分 <> 0'
    END

/* ｵｰﾙｾﾞﾛｾｯﾄ */
SET @W_agstrAll0 = dbo.fn_SetTimeTbl2('','','','','','','','','','','')

/*-----------------------*/
/*        主処理         */
/*-----------------------*/

/*------------------------------------------------------------------------*/
/*	①人員配置Fを一時ﾃｰﾌﾞﾙへInsert										  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #JINF_Tbl(' + 
			'店舗CD,部署CD,社員CD,店舗名称,部署名称,社員名称,社員区分' + 
			',出勤時間,退勤時間,労働時間,年月日)' + 
		' SELECT E_人員配置F.店舗CD,E_人員配置F.部署CD,E_人員配置F.社員CD' + 
			',M_店舗.店舗名称,M_部署.部署名称,M_社員.氏名,M_社員.社員区分' +
			',E_人員配置F.出勤時間,E_人員配置F.退勤時間,E_人員配置F.労働時間' + 
            ',E_人員配置F.年月日' +
		' FROM' + 
			' ((E_人員配置F LEFT JOIN M_店舗 ON' + 
			' (E_人員配置F.企業CD = M_店舗.企業CD AND E_人員配置F.店舗CD = M_店舗.店舗CD))' +
			' LEFT JOIN M_部署 ON ' + 
			' (E_人員配置F.企業CD = M_部署.企業CD AND E_人員配置F.部署CD = M_部署.部署CD))' + 
			' LEFT JOIN M_社員 ON' +
			' (E_人員配置F.企業CD = M_社員.企業CD AND E_人員配置F.社員CD = M_社員.社員CD) ' +
		@agstrWHERE_JIN 
EXEC(@agstrQuery)
IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/*	②勤怠Fを一時ﾃｰﾌﾞﾙへInsert											  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #KINF_Tbl(' + 
			'店舗CD,部署CD,社員CD,店舗名称,部署名称,社員名称,社員区分' + 
			',出勤時間,退勤時間,休憩1開始時間,休憩1終了時間' +
			',休憩2開始時間,休憩2終了時間,休憩3開始時間,休憩3終了時間,労働時間' +
            ',年月日)' +
		' SELECT B_勤怠F.店舗CD,B_勤怠F.部署CD,B_勤怠F.社員CD' + 
			',M_店舗.店舗名称,M_部署.部署名称,M_社員.氏名,M_社員.社員区分' +
			',B_勤怠F.出勤時間,B_勤怠F.退勤時間' + 
			',B_勤怠F.休憩1開始時間,B_勤怠F.休憩1終了時間' + 
			',B_勤怠F.休憩2開始時間,B_勤怠F.休憩2終了時間' + 
			',B_勤怠F.休憩3開始時間,B_勤怠F.休憩3終了時間' + 
			',B_勤怠F.実労働時間,B_勤怠F.年月日' +
		' FROM' + 
			' ((B_勤怠F LEFT JOIN M_店舗 ON' + 
			' (B_勤怠F.企業CD = M_店舗.企業CD AND B_勤怠F.店舗CD = M_店舗.店舗CD))' +
			' LEFT JOIN M_部署 ON ' + 
			' (B_勤怠F.企業CD = M_部署.企業CD AND B_勤怠F.部署CD = M_部署.部署CD))' + 
			' LEFT JOIN M_社員 ON' +
			' (B_勤怠F.企業CD = M_社員.企業CD AND B_勤怠F.社員CD = M_社員.社員CD) ' +
		@agstrWHERE_KIN 
EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/*	③一時ﾃｰﾌﾞﾙ(勤怠F)内の社員で、他店or他部署分の応援Fを抽出しﾜｰｸﾌｧｲﾙに  */
/*	  insert。応援分を白抜きにし勤怠ﾃﾞｰﾀをﾜｰｸﾌｧｲﾙにinsert。          	  */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrKinF CURSOR FOR
    SELECT *
      FROM #KINF_Tbl
     ORDER BY 年月日,店舗CD,部署CD,社員CD

/* カーソルOPEN */
OPEN csrKinF

/* レコードデータの読込 */
FETCH NEXT FROM csrKinF INTO
	@num_JTempcd,@num_JBusyocd,@num_Syaincd,@vcr_JTempnm,@vcr_JBusyonm,@vcr_Syainnm,@num_Syainkbn
	,@vcr_TimeStr,@vcr_TimeEnd,@vcr_BTimeStr1,@vcr_BTimeEnd1,@vcr_BTimeStr2,@vcr_BTimeEnd2
	,@vcr_BTimeStr3,@vcr_BTimeEnd3,@vcr_Jitsudo,@vcr_Nengappi

/* ▼▼▼ 件数分繰り返す(csrKinF) ▼▼▼ */
WHILE @@FETCH_STATUS <> -1
    BEGIN
		/* 同社員の他店・他部署ﾃﾞｰﾀを応援Fから抽出 */
		/* カーソル作成 */
		DECLARE csrOueF CURSOR FOR
            SELECT B_応援F.店舗CD,B_応援F.部署CD,M_店舗.店舗名称,M_部署.部署名称
                   ,B_応援F.応援開始時間,B_応援F.応援終了時間 ,B_応援F.実労働時間
              FROM (B_応援F LEFT JOIN M_店舗 ON (B_応援F.企業CD = M_店舗.企業CD AND B_応援F.店舗CD = M_店舗.店舗CD))
              LEFT JOIN M_部署 ON (B_応援F.企業CD = M_部署.企業CD AND B_応援F.部署CD = M_部署.部署CD)
             WHERE B_応援F.企業CD = @KigyoCd
               AND B_応援F.年月日 = @vcr_Nengappi
               AND B_応援F.社員CD = @num_Syaincd
               AND (B_応援F.店舗CD <> @num_JTempcd OR B_応援F.部署CD <> @num_JBusyocd)
             ORDER BY B_応援F.店舗CD,B_応援F.部署CD,B_応援F.社員CD,B_応援F.応援開始時間

		/* カーソルOPEN */
		OPEN csrOueF

		/* レコードデータの読込 */
		FETCH NEXT FROM csrOueF INTO
			@num_Tempcd,@num_Busyocd,@vcr_Tempnm,@vcr_Busyonm,@vcr_HTimeStr,@vcr_HTimeEnd,@vcr_OenJitsudo
		
		/* ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
		SET @W_agstrTimeTbl = @W_agstrAll0
		SET @vcr_SumOenJitsudo = 0

		/* 応援ﾃﾞｰﾀ有り */
		IF @@FETCH_STATUS <> -1
			BEGIN
			
			/* 応援ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
			SET @W_agstrOueTimeTbl = @W_agstrAll0
			/* 変数に格納 */
			SET @W_aglngTempcd = @num_Tempcd
			SET @W_aglngBusyocd = @num_Busyocd
			SET @W_agstrTempnm = @vcr_Tempnm
			SET @W_agstrBusyonm = @vcr_Busyonm
			SET @num_Times = 0

			/* ▽▽▽ 件数分繰り返す(csrOueF) ▽▽▽ */
			WHILE @@FETCH_STATUS <> -1
			    BEGIN
			        /* 実労働時間を加算 */
					SET @num_Times = @num_Times + @vcr_OenJitsudo
					
					/* 店舗・部署ﾌﾞﾚｲｸ時 */
					IF @W_aglngTempcd <> @num_Tempcd OR @W_aglngBusyocd <> @num_Busyocd 
						BEGIN
							IF @num_Times > 0
								BEGIN
									/* ﾜｰｸﾌｧｲﾙにInsert(応援F) */
									INSERT INTO WE_ｼﾌﾄ予定実績表(
										SESSIONID,作成日時,企業CD,店舗CD,部署CD,社員CD,年月日,店舗名称,部署名称,社員名称,社員区分 
									       ,人員時間,勤怠時間,労働時間,実労働時間) 
									VALUES(
                                        @Sessionid,@Sakuseiymd,@KigyoCd,@W_aglngTempcd,@W_aglngBusyocd,@num_Syaincd,@vcr_Nengappi
										,@W_agstrTempnm,@W_agstrBusyonm,@vcr_Syainnm,@num_Syainkbn
										,@W_agstrAll0,@W_agstrOueTimeTbl,0,@num_Times)
									
									/* 実労働時間を合計値に加算 */
									SET @vcr_SumOenJitsudo=@vcr_SumOenJitsudo+@num_Times
								END

							/* 応援ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
							SET @W_agstrOueTimeTbl = @W_agstrAll0
							/* 変数に格納 */
							SET @W_aglngTempcd = @num_Tempcd
							SET @W_aglngBusyocd = @num_Busyocd
							SET @W_agstrTempnm = @vcr_Tempnm
							SET @W_agstrBusyonm = @vcr_Busyonm
							
							SET @num_Times = 0
							
						END

					/* 応援ﾀｲﾑﾃｰﾌﾞﾙにﾌﾗｸﾞを立てる */
					SET @W_agstrOueTimeTbl = dbo.fn_SetTimeTbl2(@vcr_HTimeStr,@vcr_HTimeEnd
						,@vcr_BTimeStr1,@vcr_BTimeEnd1,@vcr_BTimeStr2,@vcr_BTimeEnd2
						,@vcr_BTimeStr3,@vcr_BTimeEnd3,'1','1',@W_agstrOueTimeTbl)
					/* ﾀｲﾑﾃｰﾌﾞﾙにﾌﾗｸﾞを立てる */
					SET @W_agstrTimeTbl = dbo.fn_SetTimeTbl2(@vcr_HTimeStr,@vcr_HTimeEnd
						,@vcr_BTimeStr1,@vcr_BTimeEnd1,@vcr_BTimeStr2,@vcr_BTimeEnd2
						,@vcr_BTimeStr3,@vcr_BTimeEnd3,'1','1',@W_agstrTimeTbl)

					/* レコードデータの読込 */
					FETCH NEXT FROM csrOueF INTO
						@num_Tempcd,@num_Busyocd,@vcr_Tempnm,@vcr_Busyonm,@vcr_HTimeStr,@vcr_HTimeEnd,@vcr_OenJitsudo
				END	
            /* △△△ 繰り返しここまで(csrOueF) △△△ */
			
			/* 未処理データの処理 */
			IF @num_Times > 0 
				BEGIN
					/* ﾜｰｸﾌｧｲﾙにInsert(応援F) */
					INSERT INTO WE_ｼﾌﾄ予定実績表(
						SESSIONID,作成日時,企業CD,店舗CD,部署CD,社員CD,年月日,店舗名称,部署名称,社員名称,社員区分 
								    ,人員時間,勤怠時間,労働時間,実労働時間) 
					VALUES(
                           @Sessionid,@Sakuseiymd,@KigyoCd,@W_aglngTempcd,@W_aglngBusyocd,@num_Syaincd,@vcr_Nengappi
						  ,@W_agstrTempnm,@W_agstrBusyonm,@vcr_Syainnm,@num_Syainkbn,@W_agstrAll0,@W_agstrOueTimeTbl,0,@num_Times)
				    
					/* 実労働時間を合計値に加算 */
					SET @vcr_SumOenJitsudo=@vcr_SumOenJitsudo+@num_Times
				END
			
			END
		
		/* カーソルCLOSE */
		Close csrOueF
		/* カーソル削除 */
		DEALLOCATE csrOueF
		
		/* ﾀｲﾑﾃｰﾌﾞﾙにﾌﾗｸﾞを立てる */
		SET @W_agstrTimeTbl = dbo.fn_SetTimeTbl2(@vcr_TimeStr,@vcr_TimeEnd
			,@vcr_BTimeStr1,@vcr_BTimeEnd1,@vcr_BTimeStr2,@vcr_BTimeEnd2
			,@vcr_BTimeStr3,@vcr_BTimeEnd3,'1','0',@W_agstrTimeTbl)
		
		/* 対象社員の実労働時間が応援Fより勤怠Fの方が多い場合Insert */
		IF @vcr_Jitsudo-@vcr_SumOenJitsudo >0 
			BEGIN
				/* ﾜｰｸﾌｧｲﾙにInsert(勤怠F) */
				INSERT INTO WE_ｼﾌﾄ予定実績表(
					SESSIONID,作成日時,企業CD,店舗CD,部署CD,社員CD,年月日,店舗名称,部署名称,社員名称,社員区分 
							    ,人員時間,勤怠時間,労働時間,実労働時間) 
				VALUES(
                       @Sessionid,@Sakuseiymd,@KigyoCd,@num_JTempcd,@num_JBusyocd,@num_Syaincd,@vcr_Nengappi
						,@vcr_JTempnm,@vcr_JBusyonm,@vcr_Syainnm,@num_Syainkbn,@W_agstrAll0,@W_agstrTimeTbl,0,@vcr_Jitsudo-@vcr_SumOenJitsudo)
			END
			
		/* レコードデータの読込 */
		FETCH NEXT FROM csrKinF INTO
			@num_JTempcd,@num_JBusyocd,@num_Syaincd,@vcr_JTempnm,@vcr_JBusyonm,@vcr_Syainnm,@num_Syainkbn
			,@vcr_TimeStr,@vcr_TimeEnd,@vcr_BTimeStr1,@vcr_BTimeEnd1,@vcr_BTimeStr2,@vcr_BTimeEnd2,@vcr_BTimeStr3
			,@vcr_BTimeEnd3,@vcr_Jitsudo,@vcr_Nengappi
	END
/* ▲▲▲ 繰り返しここまで(csrKinF) ▲▲▲  */

/* カーソルCLOSE */
Close csrKinF
/* カーソル削除 */
DEALLOCATE csrKinF

/*------------------------------------------------------------------------*/
/*	④店舗選択時に選択店舗以外のﾃﾞｰﾀを削除     	      					  */
/*------------------------------------------------------------------------*/
IF @TempCd <> '0'
    BEGIN
		SET @agstrQuery = 'DELETE FROM WE_ｼﾌﾄ予定実績表' + 
			' WHERE SESSIONID = ' + '''' + CONVERT(varchar,@Sessionid) + '''' +
			' AND 作成日時 = ' + '''' + CONVERT(varchar,@Sakuseiymd) + '''' +
			' AND 企業CD = ' + CONVERT(varchar,@KigyoCd) +
			' AND 店舗CD NOT IN (' + @TempCd + ')'
		EXEC(@agstrQuery) 
		IF @@error <> 0 GOTO Error_RollBack
	END

/*------------------------------------------------------------------------*/
/*	⑤一時ﾃｰﾌﾞﾙ(人員F)ﾃﾞｰﾀをﾜｰｸﾌｧｲﾙにinsert or Update。          	      */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrJinF CURSOR FOR
   	SELECT *
   	FROM #JINF_Tbl
   	ORDER BY 店舗CD,部署CD,社員CD

/* カーソルOPEN */
OPEN csrJinF

/* レコードデータの読込 */
FETCH NEXT FROM csrJinF INTO
	@num_Tempcd,@num_Busyocd,@num_Syaincd,@vcr_Tempnm,@vcr_Busyonm,@vcr_Syainnm,@num_Syainkbn
	,@vcr_TimeStr,@vcr_TimeEnd,@num_Times,@vcr_Nengappi

/* ﾃﾞｰﾀ有り */
IF @@FETCH_STATUS <> -1
	BEGIN

	/* ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
	SET @W_agstrTimeTbl = @W_agstrAll0
	/* 変数に格納 */
	SET @W_aglngTempcd = @num_Tempcd
	SET @W_aglngBusyocd = @num_Busyocd
	SET @W_agstrTempnm = @vcr_Tempnm
	SET @W_agstrBusyonm	= @vcr_Busyonm
	SET @W_aglngSyaincd	= @num_Syaincd
	SET @W_agstrSyainnm	= @vcr_Syainnm
	SET @W_agintSyainkbn = @num_Syainkbn
	SET @W_agintTimes = 0
	SET @W_agstrNengappi = @vcr_Nengappi

	/* ▼▼▼ 件数分繰り返す(csrJinF) ▼▼▼ */
	WHILE @@FETCH_STATUS <> -1
	    BEGIN
			/* 店舗・部署・社員・年月日ﾌﾞﾚｲｸ時 */
			IF @W_aglngTempcd <> @num_Tempcd OR @W_aglngBusyocd <> @num_Busyocd OR @W_aglngSyaincd <> @num_Syaincd OR @W_agstrNengappi <> @vcr_Nengappi
				BEGIN
					SET @numChkCd = Null
					
					/* ﾜｰｸﾃｰﾌﾞﾙ抽出 */
					SELECT @numChkCd = 店舗CD
					  FROM WE_ｼﾌﾄ予定実績表
					 WHERE SESSIONID = @SessionID
					   AND 作成日時 = @SakuseiYMD
					   AND 店舗CD = @W_aglngTempcd
					   AND 部署CD = @W_aglngBusyocd
					   AND 社員CD = @W_aglngSyaincd
					   AND 年月日 = @W_agstrNengappi
				
					/* ワークデータ登録 */
					IF @numChkCd IS Not Null
					    /* データがある場合、Update */
					    BEGIN
							UPDATE WE_ｼﾌﾄ予定実績表
							   SET 人員時間 = @W_agstrTimeTbl
							     , 労働時間 = @W_agintTimes
							 WHERE SESSIONID = @Sessionid
							   AND 作成日時 = @Sakuseiymd
							   AND 店舗CD = @W_aglngTempcd
							   AND 部署CD = @W_aglngBusyocd
							   AND 社員CD = @W_aglngSyaincd
							   AND 年月日 = @W_agstrNengappi
						END
					ELSE
					    /*データがない場合、Insert*/
					    BEGIN
							INSERT INTO WE_ｼﾌﾄ予定実績表(
								SESSIONID,作成日時,企業CD,店舗CD,部署CD,社員CD,年月日,店舗名称,部署名称,社員名称,社員区分 
							       ,人員時間,勤怠時間,労働時間,実労働時間) 
							VALUES(
                                 @Sessionid,@Sakuseiymd,@KigyoCd,@W_aglngTempcd,@W_aglngBusyocd,@W_aglngSyaincd,@W_agstrNengappi
								,@W_agstrTempnm,@W_agstrBusyonm,@W_agstrSyainnm,@W_agintSyainkbn
								,@W_agstrTimeTbl,@W_agstrAll0,@W_agintTimes,0)
					    END 

					/* ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
					SET @W_agstrTimeTbl =@W_agstrAll0
					/* 変数に格納 */
					SET @W_aglngTempcd = @num_Tempcd
					SET @W_aglngBusyocd = @num_Busyocd
					SET @W_agstrTempnm = @vcr_Tempnm
					SET @W_agstrBusyonm	= @vcr_Busyonm
					SET @W_aglngSyaincd	= @num_Syaincd
					SET @W_agstrSyainnm	= @vcr_Syainnm
					SET @W_agintSyainkbn = @num_Syainkbn
					SET @W_agintTimes = 0
					SET @W_agstrNengappi = @vcr_Nengappi
				END

			/* ﾀｲﾑﾃｰﾌﾞﾙにﾌﾗｸﾞを立てる */
			SET @W_agstrTimeTbl = dbo.fn_SetTimeTbl2(@vcr_TimeStr,@vcr_TimeEnd,'','','','','','','1','1',@W_agstrTimeTbl)
			
			/* 労働時間 */
			SET @W_agintTimes = @W_agintTimes + @num_Times

			/* レコードデータの読込 */
			FETCH NEXT FROM csrJinF INTO
				@num_Tempcd,@num_Busyocd,@num_Syaincd,@vcr_Tempnm,@vcr_Busyonm,@vcr_Syainnm,@num_Syainkbn
				,@vcr_TimeStr,@vcr_TimeEnd,@num_Times,@vcr_Nengappi
		END
	/* ▲▲▲ 繰り返しここまで(csrJinF) ▲▲▲ */

    /* 未処理データの処理 */
	SET @numChkCd = Null
	
	/* ﾜｰｸﾃｰﾌﾞﾙ抽出 */
	SELECT  @numChkCd = 店舗CD FROM WE_ｼﾌﾄ予定実績表
		WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD
			AND 店舗CD = @W_aglngTempcd AND 部署CD = @W_aglngBusyocd AND 社員CD = @W_aglngSyaincd
			AND 年月日 = @W_agstrNengappi
	
	/* ワークデータ登録 */
	IF @numChkCd IS Not Null
	    /* データがある場合、Update */
		BEGIN
			UPDATE WE_ｼﾌﾄ予定実績表 SET
				人員時間 = @W_agstrTimeTbl,労働時間 = @W_agintTimes
			WHERE SESSIONID = @Sessionid AND 作成日時 = @Sakuseiymd
				AND 店舗CD = @W_aglngTempcd AND 部署CD = @W_aglngBusyocd AND 社員CD = @W_aglngSyaincd
				AND 年月日 = @W_agstrNengappi
		END
	ELSE
	    /*データがない場合、Insert*/
	    BEGIN
			INSERT INTO WE_ｼﾌﾄ予定実績表(
				SESSIONID,作成日時,企業CD,店舗CD,部署CD,社員CD,年月日,店舗名称,部署名称,社員名称,社員区分 
			       ,人員時間,勤怠時間,労働時間,実労働時間) 
			VALUES(
                 @Sessionid,@Sakuseiymd,@KigyoCd,@W_aglngTempcd,@W_aglngBusyocd,@W_aglngSyaincd,@W_agstrNengappi
				,@W_agstrTempnm,@W_agstrBusyonm,@W_agstrSyainnm,@W_agintSyainkbn
				,@W_agstrTimeTbl,@W_agstrAll0,@W_agintTimes,0)
		END
	
	END

/* カーソルCLOSE */
Close csrJinF
/* カーソル削除 */
DEALLOCATE csrJinF

/*------------------------------------------------------------------------*/
/*	⑥ｼﾌﾄ開始時間に合わせる          	      							  */
/*------------------------------------------------------------------------*/
/*ﾜｰｸﾃｰﾌﾞﾙへ人員配置Fの情報をUpdate*/
IF @BaseTime <> 0 
	BEGIN
	UPDATE WE_ｼﾌﾄ予定実績表 SET
		人員時間 = substring(人員時間,@BaseTime * 60 + 1,1440) + substring(人員時間,1,@BaseTime * 60)
		,勤怠時間 = substring(勤怠時間,@BaseTime * 60 + 1,1440) + substring(勤怠時間,1,@BaseTime * 60)
		WHERE SESSIONID = @Sessionid
		AND 作成日時 = @Sakuseiymd
		AND 企業CD = @KigyoCd
	END

/* コミット */
COMMIT TRANSACTION
		
---=======================================================================
---    ⑥ﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を返す	  	   	  		  					  
---		ｻｰﾊﾞｰがﾄﾗﾌｨｯｸ状態の時ﾌﾟﾛｼｰｼﾞｬ実行後にAsp側でﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を	  
---		ｶｳﾝﾄすると0件となるため											  
---※新規作成時@@errorは[21502]が最大値なので、正常終了時は100000以上を戻す										  */
---=======================================================================
SELECT @intRecCnt = COUNT(*) FROM WE_ｼﾌﾄ予定実績表
	WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD
		
/* 正常処理 */
	RETURN 100000 + @intRecCnt

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

