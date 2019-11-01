SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


DROP  PROCEDURE PS_仕入先別仕入高推移表
GO 


CREATE   PROCEDURE PS_仕入先別仕入高推移表
	 @SessionID varchar(20)		/* ｾｯｼｮﾝＩＤ */
	,@SysDate varchar(19)			/* 作成日時 */
	,@KigyouCd int						/* 企業CD */
	,@TenpoCd 	varchar(500)	/* 店舗CD */
	,@KaishiYM1 varchar(7)		/* 開始年月 */
	,@KaishiYM2 varchar(7)		/* 開始年月 */
	,@KaishiYM3 varchar(7)		/* 開始年月 */
	,@KaishiYM4 varchar(7)		/* 開始年月 */
	,@KaishiYM5 varchar(7)		/* 開始年月 */
	,@KaishiYM6 varchar(7)		/* 開始年月 */
	,@KaishiYM7 varchar(7)		/* 開始年月 */
	,@KaishiYM8 varchar(7)		/* 開始年月 */
	,@KaishiYM9 varchar(7)		/* 開始年月 */
	,@KaishiYM10 varchar(7)		/* 開始年月 */
	,@KaishiYM11 varchar(7)		/* 開始年月 */
	,@KaishiYM12 varchar(7)		/* 開始年月 */
	,@KaishiM1 int     			/* 開始月 */
	,@KaishiM2 int 			/* 開始月 */
	,@KaishiM3 int 			/* 開始月 */
	,@KaishiM4 int 			/* 開始月 */
	,@KaishiM5 int 			/* 開始月 */
	,@KaishiM6 int 			/* 開始月 */
	,@KaishiM7 int 			/* 開始月 */
	,@KaishiM8 int 			/* 開始月 */
	,@KaishiM9 int 			/* 開始月 */
	,@KaishiM10 int 			/* 開始月 */
	,@KaishiM11 int 			/* 開始月 */
	,@KaishiM12 int 			/* 開始月 */
	,@HonSyubetu int			/* 本部種別 ３：本部 ３以外：店舗  */
	,@SyuSyubetu int			/* 集計種別 ０：地区 １：業態  */
	,@SyubetuNm varchar(4)		/* 種別 (地区 /業態)  */
	,@MeisaiTani int			/* 明細単位 0:店舗,1:部門,2:店舗/部門  */
	,@ChikuKei int			/* 地区/業態計 0:表示,1:非表示  */
	,@Gokei int				/* 総合計 0:表示,1:非表示  */
/* add-sta 2006/07/03 by Abe */
	,@YusenKbn int				/* 仕入先CD優先区分(0:仕入先CD 1:自社仕入先CD) */
/* add-end 2006/07/03 by Abe */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PS_仕入先別仕入高推移表
//  版数	: 001
//  機能概要	:  WS_仕入先別仕入高推移表を更新
//  引数	: 	@SessionID 		ｾｯｼｮﾝＩＤ
			@SysDate		作成日時
			@KigyouCd 		企業CD
			@TenpoCd 		店舗CD
			@KaishiYM1 		開始年月
			@KaishiYM2 		開始年月
			@KaishiYM3 		開始年月
			@KaishiYM4 		開始年月
			@KaishiYM5 		開始年月
			@KaishiYM6 		開始年月
			@KaishiYM7 		開始年月
			@KaishiYM8 		開始年月
			@KaishiYM9 		開始年月
			@KaishiYM10 		開始年月
			@KaishiYM11 		開始年月
			@KaishiYM12 		開始年月
			@KaishiM1 		開始月
			@KaishiM2 		開始月
			@KaishiM3 		開始月
			@KaishiM4 		開始月
			@KaishiM5 		開始月
			@KaishiM6 		開始月
			@KaishiM7 		開始月
			@KaishiM8 		開始月
			@KaishiM9 		開始月
			@KaishiM10 		開始月
			@KaishiM11 		開始月
			@KaishiM12 		開始月
			@HonSyubetu 	種別 ０：本部 １：店舗
			@SyuSyubetu 	種別 ０：本区 １：業態
			@SyubetuNm 		種別 (地区 /業態) 
			@MeisaiTani 	明細単位 0:店舗,1:部門,2:店舗/部門 
			@ChikuKei 		地区/業態計 0:表示,1:非表示 
			@Gokei 			総合計 0:表示,1:非表示 
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/04/02 	Ver 001 by 白石
//  更新履歴　: 2002/05/28 	Rev 1.1.1 地区・店舗ＣＤ桁数変更対応 By J.Yamaguchi
//  更新履歴　: 2003/10/10 	Rev 3.10.24 部門単位 By Yamamura
//  更新履歴　: 2005/01/11 	Rev 5.1.11 M_仕入先→M_企業仕入先に修正 By Yamamura
//            : 2006/07/03 Rev 6.7.3 自社仕入先CD対応 by 安倍
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @numShokuzaiCd	 numeric(13,0)	/* 企業食材CD */
DECLARE @numSentakuKbn	 numeric(1,0)		/* 選択区分 */
DECLARE @numYusenjuni	 numeric(4,0)		/* 優先順位 */

DECLARE @numTenpoCD	 numeric(4,0)		/* 店舗CD */
DECLARE @numSiireCD	 numeric(8,0)		/* 仕入先CD */
DECLARE @strSiireYM	 varchar(7)		/* 仕入年月 */
DECLARE @numSiiresu	 numeric(11,0)	/* 仕入実績数量 */
DECLARE @strTenpoNm	 varchar(50)		/* 店舗名称 */
DECLARE @numGyoutaiCD 	 numeric(4,0)		/* 業態CD */
DECLARE @numTikuCD	 numeric(4,0)		/* 地区CD */
DECLARE @strTikuNM	 varchar(30)		/* 地区名称 */
DECLARE @strGyoutaiNM 	 varchar(30)		/* 業態名称 */
DECLARE @strSiireNm	 varchar(30)		/* 仕入先名称 */
DECLARE @numSire01 	 numeric(11,0)	/* 仕入数０１ */
DECLARE @numSire02 	 numeric(11,0)	/* 仕入数０２ */
DECLARE @numSire03 	 numeric(11,0)	/* 仕入数０３ */
DECLARE @numSire04 	 numeric(11,0)	/* 仕入数０４ */
DECLARE @numSire05 	 numeric(11,0)	/* 仕入数０５ */
DECLARE @numSire06 	 numeric(11,0)	/* 仕入数０６ */
DECLARE @numSire07 	 numeric(11,0)	/* 仕入数０７ */
DECLARE @numSire08 	 numeric(11,0)	/* 仕入数０８ */
DECLARE @numSire09 	 numeric(11,0)	/* 仕入数０９ */
DECLARE @numSire10 	 numeric(11,0)	/* 仕入数１０ */
DECLARE @numSire11 	 numeric(11,0)	/* 仕入数１１ */
DECLARE @numSire12 	 numeric(11,0)	/* 仕入数１２ */
DECLARE @numSire01R 	 numeric(11,0)	/* 仕入数０１（読込データ） */
DECLARE @numSire02R 	 numeric(11,0)	/* 仕入数０２（読込データ） */
DECLARE @numSire03R 	 numeric(11,0)	/* 仕入数０３（読込データ） */
DECLARE @numSire04R 	 numeric(11,0)	/* 仕入数０４（読込データ） */
DECLARE @numSire05R 	 numeric(11,0)	/* 仕入数０５（読込データ） */
DECLARE @numSire06R 	 numeric(11,0)	/* 仕入数０６（読込データ） */
DECLARE @numSire07R	 numeric(11,0)	/* 仕入数０７（読込データ） */
DECLARE @numSire08R 	 numeric(11,0)	/* 仕入数０８（読込データ） */
DECLARE @numSire09R 	 numeric(11,0)	/* 仕入数０９（読込データ） */
DECLARE @numSire10R 	 numeric(11,0)	/* 仕入数１０（読込データ） */
DECLARE @numSire11R 	 numeric(11,0)	/* 仕入数１１（読込データ） */
DECLARE @numSire12R 	 numeric(11,0)	/* 仕入数１２（読込データ） */
DECLARE @numChkCd	 int			/* */ 
DECLARE @intError int				/* エラーコード */
DECLARE @strSyubetu 	 varchar(4)		/* 種別 */


DECLARE @numIdx int				/* ループカウンタ */
DECLARE @numStart int				/* 開始文字位置 */

DECLARE @agstrQuery		varchar(8000)	--SQL文字列

/*------------------*/
/*       処理      	     */
/*------------------*/
BEGIN TRANSACTION

	set @TenpoCd = replace(@TenpoCd,'.',',')


	IF @MeisaiTani<>0 AND @MeisaiTani<>3
	BEGIN
		set	@agstrQuery = 'INSERT INTO WS_仕入先別仕入高推移 '
		set	@agstrQuery = @agstrQuery + '	SELECT'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
		set	@agstrQuery = @agstrQuery + 	@SessionID + ','
		set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''','

		-- 地区指定時
		if @SyuSyubetu = 0
			begin
				set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
				set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称),'
			end
		else
			begin
				set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
				set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称),'
			end

		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
		set	@agstrQuery = @agstrQuery + '	MAX(M_店舗.店舗名称),'


		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.部門CD,'
		set	@agstrQuery = @agstrQuery + '	MAX(M_部門.部門名称),'

/* chg-sta 2006/07/03 by Abe */
		if @YusenKbn = 1 
			begin
				/* 自社仕入先CDを優先 */
/*				set @agstrQuery = @agstrQuery + ' isnull(M_企業仕入先.自社仕入先CD, right(''00000000'' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) as 仕入先CD, '
*/				set @agstrQuery = @agstrQuery + ' case when M_企業仕入先.自社仕入先CD <> '''' then '
				set @agstrQuery = @agstrQuery + ' isnull(right(''        '' + M_企業仕入先.自社仕入先CD, 8), right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) else '
				set @agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) end as 仕入先CD, '
			end
		else
			begin
				/* 仕入先CDを優先 */
				set	@agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) as 仕入先CD , '
			end
/*		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' */
/* chg-end 2006/07/03 by Abe */
--		set	@agstrQuery = @agstrQuery + '	MAX(M_仕入先.仕入先略称),'
		set	@agstrQuery = @agstrQuery + '	MAX(M_企業仕入先.仕入先略称),'

	-- 本部の時のみ本部単価使用
		if @HonSyubetu = 3 
			begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			end
		else
			begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			end

		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ','
		set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''''
/* add-sta 2006/07/03 by Abe */
		set @agstrQuery = @agstrQuery + ', S_仕入月次実績F.仕入先CD as ASPIT仕入先CD '
/* add-end 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + ' FROM '	
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F'
		set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_店舗'
		set	@agstrQuery = @agstrQuery + ' ON	M_店舗.店舗CD=S_仕入月次実績F.店舗CD '
		set	@agstrQuery = @agstrQuery + ' AND	M_店舗.企業CD=S_仕入月次実績F.企業CD '
--		set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_仕入先'
--		set	@agstrQuery = @agstrQuery + ' ON	M_仕入先.仕入先CD=S_仕入月次実績F.仕入先CD '
		set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_企業仕入先'
		set	@agstrQuery = @agstrQuery + ' ON	S_仕入月次実績F.企業CD=M_企業仕入先.企業CD '
		set	@agstrQuery = @agstrQuery + ' AND	S_仕入月次実績F.仕入先CD=M_企業仕入先.仕入先CD '
		set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_部門'
		set	@agstrQuery = @agstrQuery + ' ON	S_仕入月次実績F.企業CD=M_部門.企業CD '
		set	@agstrQuery = @agstrQuery + ' AND	S_仕入月次実績F.店舗CD=M_部門.店舗CD '
		set	@agstrQuery = @agstrQuery + ' AND	S_仕入月次実績F.部門CD=M_部門.部門CD '
		
		-- 地区指定時
		if @SyuSyubetu = 0
		BEGIN
			set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_地区	'
			set	@agstrQuery = @agstrQuery + ' ON	M_地区.企業CD=S_仕入月次実績F.企業CD '
			set	@agstrQuery = @agstrQuery + ' AND	M_地区.地区CD=M_店舗.地区CD '
		END
		else
		BEGIN
			set	@agstrQuery = @agstrQuery + ' LEFT JOIN M_業態	'
			set	@agstrQuery = @agstrQuery + ' ON	M_業態.企業CD=S_仕入月次実績F.企業CD '
			set	@agstrQuery = @agstrQuery + ' AND	M_業態.業態CD=M_店舗.業態CD '
		END
	
		set	@agstrQuery = @agstrQuery + 'WHERE '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
		
		-- 店舗指定時
		if @TenpoCd <> '0'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD IN (' + convert(varchar,@TenpoCd) + ') AND '



		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''

		set	@agstrQuery = @agstrQuery + ' group by '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.部門CD,'
/* add-sta 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + '	M_企業仕入先.自社仕入先CD, '
/* add-end 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' 

		-- 地区指定時
		if @SyuSyubetu = 0
			set	@agstrQuery = @agstrQuery + '	M_地区.地区CD'
		else
			set	@agstrQuery = @agstrQuery + '	M_業態.業態CD'

		execute(@agstrQuery)

		/* エラー時処理*/
			IF @@error <> 0  GOTO Error_RollBack
	END

--**************************************************************
-- 店舗明細作成
--**************************************************************

	IF @MeisaiTani<>1 AND @MeisaiTani<>3
	BEGIN
		set	@agstrQuery = 'INSERT INTO WS_仕入先別仕入高推移 '
		set	@agstrQuery = @agstrQuery + '	SELECT'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
		set	@agstrQuery = @agstrQuery + 	@SessionID + ','
		set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''','

		-- 地区指定時
		if @SyuSyubetu = 0
			begin
				set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
				set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称),'
			end
		else
			begin
				set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
				set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称),'
			end

		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
		set	@agstrQuery = @agstrQuery + '	MAX(M_店舗.店舗名称),'


	--2003/10/10 部門対応 --s
		set	@agstrQuery = @agstrQuery + '	99999,'
		set	@agstrQuery = @agstrQuery + '	'''','
	--2003/10/10 部門対応 --e

/* chg-sta 2006/07/03 by Abe */
		if @YusenKbn = 1
			begin
				/* 自社仕入先CDを優先 */
/*				set @agstrQuery = @agstrQuery + ' isnull(M_企業仕入先.自社仕入先CD, right(''00000000'' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) as 仕入先CD, '
*/				set @agstrQuery = @agstrQuery + ' case when M_企業仕入先.自社仕入先CD <> '''' then '
				set @agstrQuery = @agstrQuery + ' isnull(right(''        '' + M_企業仕入先.自社仕入先CD, 8), right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) else '
				set @agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) end as 仕入先CD, '
			end
		else
			begin
				/* 仕入先CDを優先 */
				set	@agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) as 仕入先CD , '
			end
/*		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' */
/* chg-end 2006/07/03 by Abe */
--		set	@agstrQuery = @agstrQuery + '	MAX(M_仕入先.仕入先略称),'
		set	@agstrQuery = @agstrQuery + '	MAX(M_企業仕入先.仕入先略称),'
	-- 本部の時のみ本部単価使用
		if @HonSyubetu = 3 
			begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			end
		else
			begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			end

		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ','
		set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ','
		set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''''
/* add-sta 2006/07/03 by Abe */
		set @agstrQuery = @agstrQuery + ', S_仕入月次実績F.仕入先CD as ASPIT仕入先CD '
/* add-end 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + ' FROM '	
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業仕入先,'
		
		-- 地区指定時
		if @SyuSyubetu = 0
			set	@agstrQuery = @agstrQuery + 'M_地区	'
		else
			set	@agstrQuery = @agstrQuery + 'M_業態	'
			
		set	@agstrQuery = @agstrQuery + 'WHERE '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
		
		-- 店舗指定時
		if @TenpoCd <> '0'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD IN (' + convert(varchar,@TenpoCd) + ') AND '

		set	@agstrQuery = @agstrQuery + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'
		set	@agstrQuery = @agstrQuery + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'

		-- 地区指定時
		if @SyuSyubetu = 0
			begin
				set	@agstrQuery = @agstrQuery + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
				set	@agstrQuery = @agstrQuery + '	M_地区.地区CD=M_店舗.地区CD AND'
			end
		else
			begin
				set	@agstrQuery = @agstrQuery + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
				set	@agstrQuery = @agstrQuery + '	M_業態.業態CD=M_店舗.業態CD AND'
			end

--		set	@agstrQuery = @agstrQuery + '	M_仕入先.仕入先CD=S_仕入月次実績F.仕入先CD AND'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=M_企業仕入先.企業CD AND'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD=M_企業仕入先.仕入先CD AND'

		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''

		set	@agstrQuery = @agstrQuery + ' group by '
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
/* add-sta 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + '	M_企業仕入先.自社仕入先CD, '
/* add-end 2006/07/03 by Abe */
		set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' 

		-- 地区指定時
		if @SyuSyubetu = 0
			set	@agstrQuery = @agstrQuery + '	M_地区.地区CD'
		else
			set	@agstrQuery = @agstrQuery + '	M_業態.業態CD'


		execute(@agstrQuery)

		/* エラー時処理*/
			IF @@error <> 0  GOTO Error_RollBack

	END
--**************************************************************
-- 合計用明細作成
--**************************************************************
--	if CHARINDEX(',',@TenpoCd) <> 0 or @TenpoCd = 0
	if @ChikuKei = 0
		begin
			set	@agstrQuery = 'INSERT INTO WS_仕入先別仕入高推移 '

			set	@agstrQuery = @agstrQuery + '	SELECT'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
			set	@agstrQuery = @agstrQuery + 	@SessionID + ','
			set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''','

			-- 地区指定時
			if @SyuSyubetu = 0
				begin
					set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
					set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称),'
					set	@agstrQuery = @agstrQuery + '	99999,'
					set	@agstrQuery = @agstrQuery + '''地区合計'','
				end
			else
				begin
					set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
					set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称),'
					set	@agstrQuery = @agstrQuery + '	99999,'
					set	@agstrQuery = @agstrQuery + '''業態合計'','
				end

--2003/10/10 部門対応 --s
	set	@agstrQuery = @agstrQuery + '	99999,'
	set	@agstrQuery = @agstrQuery + '	'''','
--2003/10/10 部門対応 --e

/* chg-sta 2006/07/03 by Abe */
			if @YusenKbn = 1 
				begin
					/* 自社仕入先CDを優先 */
/*					set @agstrQuery = @agstrQuery + ' isnull(M_企業仕入先.自社仕入先CD, right(''00000000'' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) as 仕入先CD, '
*/					set @agstrQuery = @agstrQuery + ' case when M_企業仕入先.自社仕入先CD <> '''' then '
					set @agstrQuery = @agstrQuery + ' isnull(right(''        '' + M_企業仕入先.自社仕入先CD, 8), right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) else '
					set @agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) end as 仕入先CD, '
				end
			else
				begin
					/* 仕入先CDを優先 */
					set	@agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) as 仕入先CD , '
				end
/*			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' */
/* chg-end 2006/07/03 by Abe */
--			set	@agstrQuery = @agstrQuery + '	MAX(M_仕入先.仕入先略称),'
			set	@agstrQuery = @agstrQuery + '	MAX(M_企業仕入先.仕入先略称),'

-- 本部の時のみ本部単価使用
			if @HonSyubetu = 3 
				begin
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
				end
			else
				begin
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
				end


			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ','
			set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''''
/* add-sta 2006/07/03 by Abe */
			set @agstrQuery = @agstrQuery + ', S_仕入月次実績F.仕入先CD as ASPIT仕入先CD '
/* add-end 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + ' FROM '	
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業仕入先,'
	
			-- 地区指定時
			if @SyuSyubetu = 0
				set	@agstrQuery = @agstrQuery + 'M_地区	'
			else
				set	@agstrQuery = @agstrQuery + 'M_業態	'
				
			set	@agstrQuery = @agstrQuery + 'WHERE '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
	
			-- 店舗指定時
			if @TenpoCd <> '0'
				set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD IN (' + convert(varchar,@TenpoCd) + ') AND '

			set	@agstrQuery = @agstrQuery + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'
			set	@agstrQuery = @agstrQuery + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'

			-- 地区指定時
			if @SyuSyubetu = 0
				begin
					set	@agstrQuery = @agstrQuery + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
					set	@agstrQuery = @agstrQuery + '	M_地区.地区CD=M_店舗.地区CD AND'
				end
			else
				begin
					set	@agstrQuery = @agstrQuery + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
					set	@agstrQuery = @agstrQuery + '	M_業態.業態CD=M_店舗.業態CD AND'
				end

--			set	@agstrQuery = @agstrQuery + '	M_仕入先.仕入先CD=S_仕入月次実績F.仕入先CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=M_企業仕入先.企業CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD=M_企業仕入先.仕入先CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''

			set	@agstrQuery = @agstrQuery + ' group by '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
/* add-sta 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + '	M_企業仕入先.自社仕入先CD, '
/* add-end 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' 

			-- 地区指定時
			if @SyuSyubetu = 0
				set	@agstrQuery = @agstrQuery + '	M_地区.地区CD'
			else
				set	@agstrQuery = @agstrQuery + '	M_業態.業態CD'

		execute(@agstrQuery)

		/* エラー時処理*/
			IF @@error <> 0  GOTO Error_RollBack

	END
--**************************************************************
-- 総合計用明細作成
--**************************************************************
	if @GoKei = 0
		begin
			set	@agstrQuery = 'INSERT INTO WS_仕入先別仕入高推移 '

			set	@agstrQuery = @agstrQuery + '	SELECT'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
			set	@agstrQuery = @agstrQuery + 	@SessionID + ','
			set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''','
			set	@agstrQuery = @agstrQuery + '	99999,'
			set	@agstrQuery = @agstrQuery + '''総合計'','
			set	@agstrQuery = @agstrQuery + '	99999,'
			set	@agstrQuery = @agstrQuery + '''総合計'','
--2003/10/10 部門対応 --s
			set	@agstrQuery = @agstrQuery + '	99999,'
			set	@agstrQuery = @agstrQuery + '	'''','
--2003/10/10 部門対応 --e

/* chg-sta 2006/07/03 by Abe */
		if @YusenKbn = 1 
			begin
				/* 自社仕入先CDを優先 */
/*				set @agstrQuery = @agstrQuery + ' isnull(M_企業仕入先.自社仕入先CD, right(''00000000'' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) as 仕入先CD, '
*/				set @agstrQuery = @agstrQuery + ' case when M_企業仕入先.自社仕入先CD <> '''' then '
				set @agstrQuery = @agstrQuery + ' isnull(right(''        '' + M_企業仕入先.自社仕入先CD, 8), right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8)) else '
				set @agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) end as 仕入先CD, '
			end
		else
			begin
				/* 仕入先CDを優先 */
				set	@agstrQuery = @agstrQuery + ' right(''        '' + convert(varchar, S_仕入月次実績F.仕入先CD), 8) as 仕入先CD , '
			end
/*			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD,' */
/* chg-end 2006/07/03 by Abe */
--			set	@agstrQuery = @agstrQuery + '	MAX(M_仕入先.仕入先略称),'
			set	@agstrQuery = @agstrQuery + '	MAX(M_企業仕入先.仕入先略称),'

-- 本部の時のみ本部単価使用
			if @HonSyubetu = 3 
				begin
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
				end
			else
				begin
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
					set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
				end
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ','
			set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ','
			set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''''
/* add-sta 2006/07/03 by Abe */
			set @agstrQuery = @agstrQuery + ', S_仕入月次実績F.仕入先CD as ASPIT仕入先CD '
/* add-end 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + ' FROM '	
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業仕入先,'
	
			-- 地区指定時
			if @SyuSyubetu = 0
				set	@agstrQuery = @agstrQuery + 'M_地区	'
			else
				set	@agstrQuery = @agstrQuery + 'M_業態	'
				
			set	@agstrQuery = @agstrQuery + 'WHERE '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
			
			-- 店舗指定時
			if @TenpoCd <> '0'
				set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD IN (' + convert(varchar,@TenpoCd) + ') AND '

			set	@agstrQuery = @agstrQuery + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrQuery = @agstrQuery + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'

			-- 地区指定時
			if @SyuSyubetu = 0
				begin
					set	@agstrQuery = @agstrQuery + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
					set	@agstrQuery = @agstrQuery + '	M_地区.地区CD=M_店舗.地区CD AND'
				end
			else
				begin
					set	@agstrQuery = @agstrQuery + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
					set	@agstrQuery = @agstrQuery + '	M_業態.業態CD=M_店舗.業態CD AND'
				end

--			set	@agstrQuery = @agstrQuery + '	M_仕入先.仕入先CD=S_仕入月次実績F.仕入先CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD=M_企業仕入先.企業CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD=M_企業仕入先.仕入先CD AND'
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''

			set	@agstrQuery = @agstrQuery + ' group by '
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
/* add-sta 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + '	M_企業仕入先.自社仕入先CD, '
/* add-end 2006/07/03 by Abe */
			set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.仕入先CD' 

			execute(@agstrQuery)


			/* エラー時処理*/
				IF @@error <> 0  GOTO Error_RollBack

		end

/*----------------*/
/* 正常終了時の処理  */
/*----------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN 0 	


/*--------------*/
/* エラー時の処理  */
/*-------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION
RETURN @intError



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

