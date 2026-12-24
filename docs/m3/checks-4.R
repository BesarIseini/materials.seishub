# Run with Rscript m3/checks-4.R. Only standard R packages are needed.
# BEGIN and END enclose the student code. Keep probabilities unrounded.
same <- function(a,b,tol=1e-9) {
  if (!isTRUE(all.equal(as.numeric(a),as.numeric(b),tolerance=tol)))
    stop(paste("Different results",paste(a,collapse=" "), "vs",paste(b,collapse=" ")))
}
# Enumerate binary trials as an independent check of count formulas.
patterns <- function(n) as.matrix(expand.grid(rep(list(0:1),n)))
mass <- function(b,p) apply(b,1,function(v) prod(ifelse(v==1,p,1-p)))
area <- function(f,a,b) integrate(f,a,b,rel.tol=1e-11)$value

# random-vectors.md, example 1. Rows are y, columns x.
# BEGIN
J <- outer(0:2, 0:2, function(y,x)
  choose(3,x)*choose(2,y)*choose(2,2-x-y))/choose(7,2)
print(round(rbind(colSums(J), rowSums(J), J[2,]/sum(J[2,])), 3))
print(round(sum(J[col(J)>row(J)]), 3))
# END
draws <- combn(c("v","v","v","o","o","g","g"),2)
x <- colSums(draws=="v")
y <- colSums(draws=="o")
same(ncol(draws),21)
same(table(y,x),J*21)
same(J*21,c(1,4,1,6,6,0,3,0,0))
same(colSums(J),dhyper(0:2,3,4,2))
same(rowSums(J),dhyper(0:2,2,5,2))
same(21*colSums(J),c(6,12,3))
same(21*rowSums(J),c(10,10,1))
same(J[2,]/sum(J[2,]),c(mean(x[y==1]==0),mean(x[y==1]==1),0))
same(J[2,]/sum(J[2,]),c(.4,.6,0))
same(mean(x>y),9/21)
same(2-x-y,colSums(draws=="g"))

# random-vectors.md, example 2
# BEGIN
k <- 1:3
px <- choose(3,k)*choose(5,k-1)/choose(8,2)
T2 <- sapply(k, function(i) px[i]*dbinom(0:3,i,.5))
print(round(T2*112))
print(round(T2[1,]/sum(T2[1,]), 3))
# END
a <- as.matrix(expand.grid(0:6,0:6,0:6))
occupied <- rowSums(a[rowSums(a)==6,]>0)
same(length(occupied),28)
same(table(occupied),px*28)
same(px*28,c(3,15,10))
trials <- patterns(3)
counts <- unlist(lapply(occupied,function(j) rowSums(trials[,1:j,drop=FALSE])))
same(table(counts,rep(occupied,each=8))/2,T2*112)
same(T2*112,c(6,6,0,0,15,30,15,0,5,15,15,5))
same(rowSums(T2)*112,c(26,51,30,5))
same(colSums(T2)*112,c(12,60,40))
same(T2[1,]/sum(T2[1,]),c(6,15,5)/26)
same(T2[2,2],15/28*2*.5^2)
same(weighted.mean(0:3,T2[,3]),3*.5)

# random-vectors.md, example 3
# BEGIN
p <- .4
q <- 1-p
J3 <- rbind(c(0,0,q^3), p*q^(0:2))
print(J3)
print(sum(J3[2,2:3])/sum(J3[,2:3]))
# END
b <- patterns(3)
first <- apply(b,1,function(v) match(1,v,nomatch=0))
time <- ifelse(first==0,3,first)
hit <- as.integer(first>0)
w <- mass(b,p)
same(xtabs(w~hit+time),J3)
same(J3,c(0,.4,0,.24,.216,.144))
same(colSums(J3),c(.4,.24,.36))
same(rowSums(J3),c(.216,.784))
same(sum(w[time>=2 & hit==1])/sum(w[time>=2]),.64)
same(sum(w[time==3]),q^2)
# Fixed length variant, then split off the last trial.
same(sum(w[first==1 & rowSums(b)==2]),2*p^2*q)
same(2*p^2*q,.192)
for (i in 0:2)
  same(sum(w[rowSums(b[,1:2])==i & rowSums(b)==i+1]),dbinom(i,2,p)*p)

# random-vectors.md, example 4
# BEGIN
s <- expand.grid(a=0:2, b=0:2)
p <- c(.25,.5,.25)
w <- p[s$a+1]*p[s$b+1]
x <- (s$a==1)+(s$b==1)
y <- (s$a==2)+(s$b==2)
J4 <- xtabs(w ~ y+x)
print(J4*16)
print(tapply(w,x+y,sum))
print(tapply(w,x*y,sum))
# END
M <- outer(0:2,0:2,function(j,i) dbinom(i,2,.5)*dbinom(j,2-i,.5))
same(J4,M)
same(M*16,c(1,2,1,4,4,0,4,0,0))
same(tapply(w,x+y,sum),dbinom(0:2,2,.75))
same(tapply(w,x+y,sum)*16,c(1,6,9))
same(tapply(w,x*y,sum)*16,c(12,4))
same(tapply(w,abs(x-y),sum)*16,c(5,6,5))
same(sum(w*(x*y)),.25)
same(sum(w*(x*y-.25)^2),.25*.75)
same(sum(w*(x*y-.25)^2),.1875)
mx <- sum(w*x)
my <- sum(w*y)
cv <- sum(w*(x-mx)*(y-my))
vx <- sum(w*(x-mx)^2)
vy <- sum(w*(y-my)^2)
same(c(mx,my,vx,vy,cv),c(1,.5,.5,.375,-.25))
same(cv,sum(w*x*y)-mx*my)
same(cv/sqrt(vx*vy),-1/sqrt(3))
same(vx+vy+2*cv,sum(w*(x+y-mx-my)^2))
same(sum(w[x+y>=1]),15/16)
same(sum(w[x+y==1 & y<2])/sum(w[y<2]),6/15)
same(sum(w[x>0 & y==0]),8/16)

# random-vectors.md, example 5
# BEGIN
Fxy <- function(a,b) sum(w[x<a & y<b])
corners <- c(Fxy(2,2),Fxy(1,2),Fxy(2,1),Fxy(1,1))
print(corners*16)
print(c(sum(corners*c(1,-1,-1,1)), Fxy(2,Inf)))
# END
same(corners*16,c(11,3,5,1))
same(sum(corners*c(1,-1,-1,1)),J4[2,2])
same(Fxy(2,Inf),sum(colSums(J4)[1:2]))
same(Fxy(2,Inf),12/16)
same(Fxy(1.5,1.5),Fxy(2,2))
same(rowSums(J4[,1:2])/Fxy(2,Inf),c(5,6,1)/12)
# Checks 1-3. Missing independent cell, continuous triangle, grouped payoff.
a <- c(.3,.7)
b <- c(.4,.6)
ind <- outer(b,a)
same(ind[1,1]/sum(ind[1,]),.3)
same(ind,c(.12,.18,.28,.42))
same(sum(ind*outer(0:1,0:1)),sum(a*(0:1))*sum(b*(0:1)))
same(area(function(u) 2-u,0,2),2)
same(area(function(u) (2-u)/2,1,2),1/4)
g <- 3*(x+y)-4
same(tapply(w,g,sum),c(1,6,9)/16)
same(sort(unique(g)),c(-4,-1,2))
same(sum(w[g>0]),9/16)
same(sum(w*g),.5)
same(sum(w*(g-.5)^2),9*(vx+vy+2*cv))
same(sum(w*(g-.5)^2),3.375)

# conditional-probability.md, formulas. Two fair bits and their agreement.
bits <- patterns(2)
ev <- cbind(bits,bits[,1]==bits[,2])
same(colMeans(ev),rep(.5,3))
same(combn(3,2,function(i) mean(rowSums(ev[,i])==2)),rep(.25,3))
same(mean(rowSums(ev)==3),1/4)
same(prod(colMeans(ev)),1/8)
# Example 1. Rows A, not A. Columns B, not B.
# BEGIN
tab <- matrix(c(.3,.1,.2,.4), 2, byrow=TRUE)
print(round(c(prop.table(tab,1)[,1], prop.table(tab,2)[1,1],
              1-tab[2,2], 1-tab[2,1]), 3))
# END
u <- 1:10
A <- u<=4
B <- u %in% c(1:3,5:6)
same(c(mean(A),mean(B),mean(A&B)),c(.4,.5,.3))
same(table(!A,!B)/10,tab)
same(c(mean(B[A]),mean(B[!A]),mean(A[B]),mean(A|B),mean(A|!B)),
     c(.75,1/3,.6,.6,.8))
same(c(.3/.4,(.5-.3)/.6,.3/.5,.4+.5-.3,1-(.5-.3)),
     c(.75,1/3,.6,.6,.8))
# Example 2. One source twice versus two fresh sources.
# BEGIN
prior <- c(2,3,5)/10
r <- c(.9,.6,.12)
joint <- prior*r
u <- sum(joint)
post <- joint/u
print(round(c(joint, u, post), 3))
print(round(c(sum(post*r), post[3]^2, 1-(1-post[3])^2,
              prior[3]*(1-r[3])/(1-u)), 3))
# END
id <- rep(1:3,c(2,3,5)*100)
pass <- rep(1:100,10)<=100*r[id]
same(table(id[pass])/length(id),joint)
same(c(joint,u,post),c(.18,.18,.06,.42,3/7,3/7,1/7))
same(mean(pass),u)
same(mean(r[id[pass]]),sum(prior*r^2)/u)
same(sum(post*r),.66)
same(mean(id[!pass]==3),22/29)
same(prior[3]*(1-r[3])/(1-u),22/29)
pair <- expand.grid(id[pass],id[pass])
same(mean(pair[,1]==3 & pair[,2]==3),1/49)
same(mean(pair[,1]==3 | pair[,2]==3),13/49)
same(c(post[3]^2,1-(1-post[3])^2),c(1,13)/49)
same(prior*c(15,10,2)/sum(prior*c(15,10,2)),post)
# Example 3
# BEGIN
prior <- c(2,4)/6
lik <- dhyper(1, c(3,2), c(3,4), 2)
joint <- prior*lik
print(round(c(lik, sum(joint), joint/sum(joint)), 3))
# END
src <- c(1,1,0,0,0,0)
mix <- sapply(src,function(v) colSums(combn(c(1,1,0,0,0,v),2))==1)
same(colMeans(mix),lik[2-src])
same(lik,c(9,8)/15)
same(mean(mix),5/9)
same(sum(joint),5/9)
same(joint/sum(joint),c(9,16)/25)
same(sum(mix[,src==1])/sum(mix),9/25)
same(choose(6,2),15)
# Example 4
# BEGIN
prior <- diff(punif(c(0,2,7,10),0,10))
lik <- dbinom(2,c(1,3,4),.5)
u <- sum(prior*lik)
print(c(prior, lik, u))
print(round(c(prior[2]*lik[2]/u, 1/u), 3))
# END
same(prior,c(.2,.5,.3))
same(lik,sapply(c(1,3,4),function(n) mean(rowSums(patterns(n))==2)))
same(lik,c(0,3/8,6/16))
times <- rep(1:10,each=16)
trials <- patterns(4)[rep(1:16,10),]
success <- rowSums(trials*(col(trials)<=ifelse(times<=2,1,ifelse(times<=7,3,4))))==2
same(mean(success),u)
same(u,.3)
same(mean(times[success]<=7),.625)
same(prior[2]*lik[2]/u,5/8)
same(sum((1:200)*dgeom(0:199,u)),10/3)
# Example 5
# BEGIN
h <- dhyper(2,3,5,2)
lik <- punif(6,c(0,4),c(6,12))-punif(3,c(0,4),c(6,12))
u <- sum(c(h,1-h)*lik)
print(round(c(h, lik, u, h*lik[1]/u), 4))
# END
same(h,3/28)
same(h,mean(colSums(combn(c(rep(1,3),rep(0,5)),2))==2))
same(lik,c(3/6,2/8))
same(u,31/112)
same(h*lik[1]/u,6/31)
parts <- mapply(function(a,b) area(function(t) dunif(t,a,b),3,6),c(0,4),c(6,12))
same(parts,lik)
# Checks 1-3
k <- 0:2
pr <- dbinom(k,2,.5)
same(sum(pr*(1-k/2)),.5)
same(pr[1]/sum(pr*(1-k/2)),.5)
b <- patterns(2)
same(mean(b[,1]==0),.5)
same(mean(rowSums(b[b[,1]==0,,drop=FALSE])==0),.5)
u <- ppois(1,2,lower.tail=FALSE)+dpois(1,2)*.5
same(u,1-2*exp(-2))
same(u,sum(dpois(2:60,2))+.5*dpois(1,2))
same(dpois(1,2)*.5/u,exp(-2)/(1-2*exp(-2)))
same(area(function(x) 1-x,0,1),.5)
same(area(function(x) 1-x,.5,1),1/8)
same((1/8)/.5,.25)

# bernoulli.md, example 1
# BEGIN
n <- 8
p <- .25
u <- pbinom(2,n,p,lower.tail=FALSE)
print(round(c(dbinom(3,n,p),1-dbinom(0,n,p),u,
              pbinom(3,12,u,lower.tail=FALSE)), 4))
print(round(pbinom(2,n,c(.2,.25,.5),lower.tail=FALSE), 4))
# END
b <- patterns(n)
k <- rowSums(b)
w <- mass(b,p)
same(c(sum(w[k==3]),sum(w[k>0]),sum(w[k>=3])),
     c(choose(n,3)*p^3*(1-p)^5,1-(1-p)^8,u))
same(choose(n,3),56)
same(choose(n,2),28)
same(1-sum(choose(n,0:2)*p^(0:2)*(1-p)^(8:6)),u)
same(ceiling(.375*n),3)
same(pbinom(2,n,c(.2,.25,.5),lower.tail=FALSE),
     sapply(c(.2,.25,.5),function(t) sum(mass(b,t)[k>=3])))
bb <- patterns(12)
same(sum(mass(bb,u)[rowSums(bb)>=4]),1-pbinom(3,12,u))
same(sum(k*w),n*p)
same(sum(k^2*w),n*p*(1-p)+(n*p)^2)
same(sum(k/n*w),p)
same(sum(outer(dbinom(0:3,3,p),dbinom(0:5,5,p))),1)
same(tapply(w,k,sum),dbinom(0:8,8,p))
same(sum(w*rowSums(b[,1:3])*rowSums(b[,4:8])),3*p*5*p)
# Example 2
# BEGIN
p <- .25
m <- ceiling(log(.2)/log(1-p))
print(c(m, 1-(1-p)^c(m-1,m)))
print(round(c(dgeom(3,p), dnbinom(3,3,p),
              pnbinom(2,3,p,lower.tail=FALSE)), 4))
# END
same(m,which(1-pbinom(0,1:20,p)>=.8)[1])
same(m,6)
same(pgeom(c(4,5),p),1-(1-p)^c(5,6))
same(dgeom(3,p),.75^3*.25)
same(dnbinom(3,3,p),choose(5,2)*p^3*(1-p)^3)
same(choose(5,2),10)
same(pnbinom(2,3,p,lower.tail=FALSE),pbinom(2,5,p))
same(sum(w[rowSums(b[,1:5])==2 & b[,6]==1]),dnbinom(3,3,p))
same(sum(w[rowSums(b[,1:5])<=2]),pbinom(2,5,p))
same(1-p,.75)
# Example 3
# BEGIN
for (n in c(14,15)) {
  p <- .4
  k <- 0:n
  prob <- dbinom(k,n,p)
  print(c(n*p-(1-p), n*p+p))
  print(k[abs(prob-max(prob)) < 1e-12])
}
# END
for (n in c(14,15)) {
  k <- 0:n
  pr <- choose(n,k)*p^k*(1-p)^(n-k)
  same(pr,dbinom(k,n,p))
  same(pr[-1]/pr[-length(pr)],(n-k[-length(k)])/(1:n)*p/(1-p))
  same(c(n*p-(1-p),n*p+p),if(n==14) c(5,6) else c(5.4,6.4))
  same(k[abs(pr-max(pr))<1e-12],if(n==14) c(5,6) else 6)
}
same(dbinom(5,14,p),dbinom(6,14,p))
# Example 4, two de Moivre-Laplace approximations. No continuity correction.
# BEGIN
n <- 400
p <- .2
mu <- n*p
s <- sqrt(n*p*(1-p))
z <- (c(68,90)-mu)/s
print(c(mu,s,z))
print(round(c(dnorm(z[2])/s, diff(pnorm(z)),
              pnorm(z[2],lower.tail=FALSE),pnorm(z[2])), 4))
print(round(c(dbinom(90,n,p), pbinom(90,n,p)-pbinom(67,n,p)),4))
print(round(c(qnorm(.9332),mu+s*qnorm(.9332)), 2))
# END
same(c(mu,s,z),c(80,8,-1.5,1.25))
phi <- function(t) exp(-t^2/2)/sqrt(2*pi)
same(dnorm(z[2])/s,exp(-1.25^2/2)/sqrt(2*pi*400*.2*.8))
same(diff(pnorm(z)),area(phi,-1.5,1.25))
same(pnorm(z[2]),area(phi,-Inf,1.25))
same(1-pnorm(z[2]),area(phi,1.25,Inf))
same(pnorm(z),pnorm(c(68,90),80,8))
exact <- function(j) choose(n,j)*p^j*(1-p)^(n-j)
same(dbinom(90,n,p),exact(90))
same(pbinom(90,n,p)-pbinom(67,n,p),sum(exact(68:90)))
same(qnorm(.9332),uniroot(function(z) area(phi,-Inf,z)-.9332,c(0,4),tol=1e-12)$root)
same(round(qnorm(.9332),2),1.50)
same(round(mu+s*qnorm(.9332)),92)
same(mu+s*1.5,92)
same(round(pnorm(1.5),4),.9332)
same(1-s^2/(2*s)^2,.75)
same(diff(pnorm(c(-2,2))),area(phi,-2,2))
same(mu+c(-2,2)*s,c(64,96))
# Example 5
# BEGIN
n <- 1200
p <- .0035
lambda <- n*p
j <- qpois(.90,lambda)
k <- j+0:2
print(lambda)
print(rbind(k, poisson=round(ppois(k-1,lambda),4),
               exact=round(pbinom(k-1,n,p),4)))
# END
same(lambda,4.2)
a <- 0:20
pois <- cumsum(exp(-lambda)*lambda^a/factorial(a))
bin <- cumsum(choose(n,a)*p^a*(1-p)^(n-a))
same(pois,ppois(a,lambda))
same(bin,pbinom(a,n,p))
same(j,which(pois>=.90)[1]-1)
same(k[which.min(abs(ppois(k-1,lambda)-.9))],which.min(abs(pois-.9)))
# Checks 1-3
values <- c(0,1,3)
pays <- c(.5,.3,.2)
same(sum(outer(pays,pays)[outer(values,values,"+")<=2]),.8^2)
same(.8^2,.64)
same(dbinom(0,2,.2),.64)
same(sum((3:300)*dnbinom(0:297,3,.375)),8)
same(3/8,.375)
same((8-9)/(2/sqrt(36)),-3)
same(pnorm(-3)<.05,-3<qnorm(.05))
same(round(qnorm(.05),3),-1.645)
same(round(pnorm(-3),4),round(area(phi,-Inf,-3),4))
same(1-1/2^2,.75)
same(round(2*pnorm(2)-1,4),.9545)
# Display rounding and the two different cutoff rules, examples 1-5.
same(round(c(dbinom(3,8,.25),1-dbinom(0,8,.25),1-pbinom(2,8,.25),
            1-pbinom(3,12,1-pbinom(2,8,.25))),4),c(.2076,.8999,.3215,.5724))
same(round(1-pbinom(2,8,c(.2,.25,.5)),4),c(.2031,.3215,.8555))
same(round(pgeom(c(4,5),.25),4),c(.7627,.8220))
same(round(c(dgeom(3,.25),dnbinom(3,3,.25),pbinom(2,5,.25)),4),
     c(.1055,.0659,.8965))
same(round(c(dnorm(1.25)/8,diff(pnorm(c(-1.5,1.25))),
             pnorm(-1.25),pnorm(1.25)),4),c(.0228,.8275,.1056,.8944))
same(round(c(dbinom(90,400,.2),sum(dbinom(68:90,400,.2))),4),c(.0224,.8472))
same(k,c(7,8,9))
same(round(pois[7:8],4),c(.8675,.9361))
same(round(bin[7:8],4),c(.8678,.9364))
same(c(which.min(abs(bin-.9)),which(bin>=.9)[1]),c(7,8))
# Variations on the random-vectors and conditional-probability pages.
two <- expand.grid(i=1:3,j=1:3)
two <- two[two$i!=two$j,]
lab <- c(1,1,2)
same(mean(lab[two$i]==1 & lab[two$j]==1),1/3)
# coin three times, once more after three equal sides
b <- patterns(4)
v <- mass(b,rep(.5,4))
again <- rowSums(b[,1:3]) %in% c(0,3)
same(sum(v[again & rowSums(b)==4]),1/16)
same(sum(v[rowSums(b)==0]),1/16)
same(sum(v[b[,1]==1 & b[,2]==0 & b[,3]==1]),1/8)
# tickets 1, 2, 3 until an odd number
ord <- as.matrix(expand.grid(1:3,1:3,1:3))
ord <- ord[apply(ord,1,function(r) length(unique(r))==3),]
same(mean(ord[,1]==2 & ord[,2]==1),1/6)
same(mean(apply(ord,1,function(r) which(r==1)<which(r==3))),1/2)
d <- expand.grid(a=1:6,b=1:6)
same(mean(pmin(d$a,d$b)==2 & pmax(d$a,d$b)==5),2/36)
same(mean(pmin(d$a,d$b)==2 & pmax(d$a,d$b)==2),1/36)
kinds <- choose(3,1:3)*choose(5,0:2)
same(kinds,c(3,15,10))
same(sum(kinds),choose(6+3-1,3-1))
same(kinds*.5^(1:3),c(1.5,3.75,1.25))
same(round(3.75/6.5,3),.577)
same((kinds*.5^(1:3)/sum(kinds*.5^(1:3)))[2],15/26)
cat("All checks passed.\n")
