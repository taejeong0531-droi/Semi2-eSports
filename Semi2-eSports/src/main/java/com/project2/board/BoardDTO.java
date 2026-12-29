package com.project2.board;

import java.sql.*;

public class BoardDTO {

	private int boardIdx;
    private int memberIdx;
    private Integer matchIdx;
    private String category;
    private String title;
    private String content;
    private int hitCnt;
    private Date regDate;
    private int likeCnt;
    private String writerName;
    
	public BoardDTO() {

	}

	

	public BoardDTO(int boardIdx, int memberIdx, Integer matchIdx, String category, String title, String content,
			int hitCnt, Date regDate, int likeCnt) {
		super();
		this.boardIdx = boardIdx;
		this.memberIdx = memberIdx;
		this.matchIdx = matchIdx;
		this.category = category;
		this.title = title;
		this.content = content;
		this.hitCnt = hitCnt;
		this.regDate = regDate;
		this.likeCnt = likeCnt;
	}



	public int getBoardIdx() {
		return boardIdx;
	}



	public void setBoardIdx(int boardIdx) {
		this.boardIdx = boardIdx;
	}



	public int getMemberIdx() {
		return memberIdx;
	}



	public void setMemberIdx(int memberIdx) {
		this.memberIdx = memberIdx;
	}



	public Integer getMatchIdx() {
		return matchIdx;
	}



	public void setMatchIdx(Integer matchIdx) {
		this.matchIdx = matchIdx;
	}



	public String getCategory() {
		return category;
	}



	public void setCategory(String category) {
		this.category = category;
	}



	public String getTitle() {
		return title;
	}



	public void setTitle(String title) {
		this.title = title;
	}



	public String getContent() {
		return content;
	}



	public void setContent(String content) {
		this.content = content;
	}



	public int getHitCnt() {
		return hitCnt;
	}



	public void setHitCnt(int hitCnt) {
		this.hitCnt = hitCnt;
	}



	public Date getRegDate() {
		return regDate;
	}



	public void setRegDate(Date regDate) {
		this.regDate = regDate;
	}



	public int getLikeCnt() {
		return likeCnt;
	}

	public void setLikeCnt(int likeCnt) {
		this.likeCnt = likeCnt;
	}

	public String getWriterName() {
	    return writerName;
	}

	public void setWriterName(String writerName) {
	    this.writerName = writerName;
	}

}